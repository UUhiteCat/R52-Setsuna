/* FW 1.3.2. Playback and WAV conversion follow RC2.20. All file access is
 * owned by the existing OGSettings tick, never a GUI or shutter callback. */
#include "audio.h"
typedef uint32_t u32;
typedef uint64_t u64;
typedef struct { u64 pcm, bytes; u32 khz, bits, channels, unused; } Sample;
typedef struct {
    u32 status, ticks, rate, channels, bits, frames, bytes, drive;
    u64 pcm, table;
} Receipt;
_Static_assert(sizeof(Sample)==32 && sizeof(Receipt)==48,"FW132 layout");
extern volatile Receipt sound_state;
extern const volatile u32 volume_receipt[];
extern int photo_service_tick(void *,u32);
#define TABLE (*(volatile Sample *volatile *)0x27af10ul)
#define OPEN ((int(*)(const char *,u32))0xe115dfe0ul)
#define SEEK ((int64_t(*)(int,int64_t,u32))0xe115e760ul)
#define READ ((int64_t(*)(int,void *,u64))0xe115e2b0ul)
#define CLOSE ((int(*)(int))0xe115e160ul)
#define ALLOC ((void *(*)(u64))0xe144ba00ul)
#define FREE ((void(*)(void *))0xe144ba20ul)
enum { WAIT, MISSING, BAD_WAV, NO_MEMORY, IO_ERROR, TABLE_CHANGED, PUBLISHED, ACTIVE, TIMEOUT, AMBIGUOUS, SAVE_ERROR, NO_VOLUME, FACTORY };
enum { HEAD=2400, TAIL=3000, ORIGINAL=HEAD+TAIL, RATE=24000, BLOCK=6144, MAX_FILE=2*48000*6+65536 };
typedef struct {
    uint16_t tag, channels;
    u32 rate, byte_rate;
    uint16_t stride, bits;
} Format;
_Static_assert(sizeof(Format)==16,"WAVE fmt");
static int exact(int fd,void *dst,u32 n){
    return READ(fd,dst,n)==n;
}
/* Bounded RIFF scan. LIST, JUNK, bext and other metadata may surround
 * fmt and data. Only a single integer PCM stream is accepted. */
static u32 parse(int fd,Format *fmt){
    u32 riff[3],part[2],start=0,bytes=0;
    if(!exact(fd,riff,12) || riff[0]!=0x46464952 || riff[2]!=0x45564157 ||
       riff[1]>MAX_FILE-8 || riff[1]<36)return 0;
    u32 size=riff[1]+8,at=12;
    if(SEEK(fd,0,2)!=size)return 0;
    fmt->tag=0;
    for(u32 i=0;i<32 && size-at>=8;i++){
        if(SEEK(fd,at,0)!=at || !exact(fd,part,8))return 0;
        at+=8;
        u32 n=part[1];
        if(n>size-at || n+(n&1)>size-at)return 0;
        if(part[0]==0x20746d66){
            if(fmt->tag || n<16 || !exact(fd,fmt,16))return 0;
            if(fmt->tag==0xfffe){
                /* WAVE_FORMAT_EXTENSIBLE with integer PCM subformat. */
                u32 ext[6];
                if(n<40 || !exact(fd,ext,24) || ext[0]!=(22u|((u32)fmt->bits<<16)) ||
                   ext[2]!=1 || ext[3]!=0x00100000 || ext[4]!=0xaa000080 || ext[5]!=0x719b3800)return 0;
            }else if(fmt->tag!=1)return 0;
        }else if(part[0]==0x61746164){
            if(start || !n)return 0;
            start=at;bytes=n;
        }
        at+=n+(n&1);
    }
    if(at!=size || !start || !fmt->tag || (fmt->channels!=1 && fmt->channels!=2) ||
       (fmt->bits!=16 && fmt->bits!=24) || fmt->stride!=fmt->channels*(fmt->bits/8) ||
       (fmt->rate!=24000 && fmt->rate!=32000 && fmt->rate!=44100 && fmt->rate!=48000) ||
       fmt->byte_rate!=fmt->rate*fmt->stride || bytes%fmt->stride || bytes>2*fmt->byte_rate ||
       (bytes/fmt->stride)*RATE < fmt->rate ||
       SEEK(fd,start,0)!=start)return 0;
    return bytes;
}
static int sample(const uint8_t *end){
    return (int16_t)(end[-2] | (end[-1]<<8));
}
/* Integer area resampling, carrying phase between blocks. One input frame
 * covers 24000 units, one output frame covers rate units. BLOCK is divisible
 * by every accepted frame size. The accumulator fits in signed 32 bits. */
static int convert(int fd,const Format *fmt,u32 bytes,int16_t *out,u32 samples){
    uint8_t *block=ALLOC(BLOCK);
    if(!block)return NO_MEMORY;
    u32 used=0,left=fmt->rate;
    int sum=0,peak=0;
    while(bytes){
        u32 n=bytes>BLOCK?BLOCK:bytes;
        if(!exact(fd,block,n)){FREE(block);return IO_ERROR;}
        bytes-=n;
        for(u32 at=fmt->stride;at<=n;at+=fmt->stride){
            const uint8_t *end=block+at;
            int v=sample(end);
            if(fmt->channels==2)v=(v+sample(end-fmt->stride/2))/2;
            if(left>RATE){
                sum+=v*RATE;left-=RATE;
            }else{
                int y=(sum+v*(int)left)/(int)fmt->rate;
                out[used++]=(int16_t)y;
                if(y>peak)peak=y;
                if(-y>peak)peak=-y;
                sum=v*(int)(RATE-left);
                left+=fmt->rate-RATE;
            }
        }
    }
    FREE(block);
    if(used==0)return BAD_WAV;
    /* Preserve quiet WAVs and attenuate loud ones to the V1 kit's -6 dBFS. */
    if(peak>16384)for(u32 i=0;i<used;i++)out[i]=(int16_t)(out[i]*16384/peak);
    while(used<samples)out[used++]=0;
    return PUBLISHED;
}

/* These three functions are the original file helpers in the plugin,
 * project/v72_dgo_rc2_15/storage.c. They only receive explicit card paths. */
extern int photo_card_load(const char *,void *,u32);
extern int photo_card_save(const char *,const void *,u32);
extern u32 photo_card_crc(const void *,u32);
typedef struct { uint16_t attr,pad[3]; u64 size,time1,time2; char name[104]; } Entry;
_Static_assert(sizeof(Entry)==0x88,"directory ABI");
#define FIRST ((uintptr_t(*)(const char *,Entry *))0xe115ea50ul)
#define NEXT ((int(*)(uintptr_t,Entry *))0xe115eb70ul)
#define LAST ((int(*)(uintptr_t))0xe115ec40ul)
#define ROOT "?:/CFG/SOUND/"
#define FIXED "SHUTTER.WAV"
enum { LIMIT=8, NAMELEN=104, SCAN=64, MAGIC=0x31444e53 };
typedef struct { u32 magic,seq; char name[NAMELEN]; u32 crc; } Pref;
_Static_assert(sizeof(Pref)==116,"R52SND0/1 card record");
typedef struct { u64 pcm; u32 bytes,rate,channels,bits,frames; } Clip;
typedef struct {
    /* Only count and names are shared immutably, after the ready release. */
    u32 ready,request,current,error,count;
    char names[LIMIT][NAMELEN];
    /* Following fields are private to the existing worker. */
    Clip clips[LIMIT+1];
    volatile Sample *table;
    u64 expected;
    u32 length,drive,seq,next_slot,persisted,target,staged;
    char path[sizeof(ROOT)-1+NAMELEN];
    Pref config[2];
    u64 factory_head, factory_tail, expected_head;
    u32 head_length;
} Audio;
static Audio bank;
_Static_assert(sizeof(Audio)<=2048,"audio BSS reservation");
#define GET(x) __atomic_load_n(&(x),__ATOMIC_ACQUIRE)
#define SET(x,v) __atomic_store_n(&(x),(v),__ATOMIC_RELEASE)

u32 sound_count(void){return GET(bank.ready) ? bank.count : 0;}
const char *sound_name(u32 index){
    return index && index<=sound_count()?bank.names[index-1]:"";
}
u32 sound_current(void){return GET(bank.current);}
u32 sound_display(void){
    u32 cmd=GET(bank.request);
    return cmd?cmd-1:sound_current();
}
u32 sound_busy(void){
    return !GET(bank.ready) ? volume_receipt[1]<=1 : GET(bank.request)!=0;
}
u32 sound_error(void){
    return volume_receipt[1]>1 ? NO_VOLUME : GET(bank.error);
}
/* The GUI is the only writer of generation and offered. Zero means canceled.
 * Retain the accepted token until focus changes: ABeep dequeues asynchronously.
 * Keep current and persistent configuration completely separate from audition. */
extern int snd_preview_play(u64 pcm,u32 bytes,u32 token);
extern volatile u32 snd_preview_installed;
static u32 generation,offered,handled,busy_token,retries;
u32 sound_preview(u32 index){
    if(!GET(bank.ready) || index>bank.count || GET(bank.request) ||
       volume_receipt[1]!=1 || GET(snd_preview_installed)!=1)return 0;
    u32 token=(++generation<<4)|(index+1);
    SET(offered,token);
    return 1;
}
int sound_preview_valid(u32 token){
    return token && GET(offered)==token && !GET(bank.request);
}
void sound_preview_cancel(void){SET(offered,0);}
int sound_select(u32 index){
    sound_preview_cancel();
    if(!GET(bank.ready)||index>bank.count||volume_receipt[1]!=1)return 0;
    if(!bank.count)return 1;
    u32 zero=0;
    return __atomic_compare_exchange_n(&bank.request,&zero,index+1,0,
                                       __ATOMIC_ACQ_REL,__ATOMIC_RELAXED);
}

static u32 lower(uint8_t c){return c>='A' && c<='Z'?c+32u:c;}
static int cmp(const char *a,const char *b){
    while(*a && lower(*a)==lower(*b)){a++;b++;}
    return (int)lower(*a)-(int)lower(*b);
}
static int is_wav(const char *name){
    u32 n=0;
    if(name[0]=='.')return 0;
    while(n<NAMELEN && name[n]){
        char c=name[n++];
        if(c=='/' || c=='\\' || c==':' || (uint8_t)c<32)return 0;
    }
    return n>4 && n<NAMELEN && !cmp(name+n-4,".wav");
}
static void copy_name(char *dst,const char *src){
    for(u32 i=0;i<NAMELEN;i++){
        dst[i]=*src;
        if(*src)src++;
    }
}
static char *path(const char *name){
    copy_name(bank.path+sizeof(ROOT)-1,name);
    return bank.path;
}
static char *config_path(u32 slot){
    return path(slot?"R52SND1.CFG":"R52SND0.CFG");
}
static int owns_drive(void){
    return volume_receipt[1]==1 && volume_receipt[5]==bank.drive &&
           (bank.drive=='A'||bank.drive=='B');
}
static int mono(volatile Sample *s){
    return s->khz==24 && s->bits==16 && s->channels==1;
}
static int owns_table(void){
    volatile Sample *t=bank.table;
    return t && t==TABLE && t[3].pcm==bank.expected && t[3].bytes==bank.length
        && t[1].pcm==bank.expected_head && t[1].bytes==bank.head_length
        && t[2].pcm==bank.factory_tail && t[2].bytes==TAIL
        && mono(t+1) && mono(t+2) && mono(t+3);
}
/* FW132 AudioSE_ChangeVolume distributes one shutter setting into three
 * per-event playback levels. Leave the setting (0x1d6) and the native
 * tail descriptor intact. A zero level is handled before queue admission
 * so event 3 cannot stop the long foreground sound or replay a silent WAV. */
static void tail_level(volatile Sample *t,u32 custom){
    volatile uint8_t *v=(volatile uint8_t *)t+0x1ac;
    uint8_t level=custom?0:v[4];
    if(v[3]!=level)v[3]=level;
}
static int valid_pref(u32 slot){
    Pref *p=&bank.config[slot];
    return photo_card_load(config_path(slot),p,sizeof(*p)) &&
           p->magic==MAGIC && p->crc==photo_card_crc(p,sizeof(*p)-4) &&
           (!p->name[0] || is_wav(p->name));
}
static u32 save_choice(u32 index){
    if(bank.persisted==index)return 0;
    u32 slot=bank.next_slot;
    Pref *p=&bank.config[slot];
    p->magic=MAGIC;p->seq=bank.seq+1;
    copy_name(p->name,index?bank.names[index-1]:"");
    p->crc=photo_card_crc(p,sizeof(*p)-4);
    if(!owns_drive() || !photo_card_save(config_path(slot),p,sizeof(*p)))return SAVE_ERROR;
    bank.persisted=index;bank.seq=p->seq;bank.next_slot=slot^1;
    return 0;
}
/* Keep the first eight playable WAVs in case-insensitive filename order.
 * The conventional name wins the first slot, even when the list is full. */
static void consider(const char *name){
    u32 pos=0;
    int fixed=!cmp(name,FIXED);
    while(pos<bank.count){
        const char *other=bank.names[pos];
        int diff=cmp(name,other);
        if(!diff)return;
        if(fixed || (cmp(other,FIXED) && diff<0))break;
        pos++;
    }
    if(pos==LIMIT)return;
    int fd=OPEN(path(name),0);
    if(fd<0)return;
    Format f;
    u32 bytes=parse(fd,&f);
    if(CLOSE(fd)||!bytes)return;
    if(bank.count<LIMIT)bank.count++;
    for(u32 i=bank.count-1;i>pos;i--)copy_name(bank.names[i],bank.names[i-1]);
    copy_name(bank.names[pos],name);
}
__attribute__((noinline)) static int scan(void){
    Entry e;
    e.name[0]=0;
    uintptr_t h=FIRST(path(""),&e);
    if(!h || (h&1)){
        /* Preserve explicit SHUTTER.WAV when the directory cannot be listed. */
        consider(FIXED);
        return 0;
    }
    int rc=0;
    for(u32 n=0;n<SCAN && e.name[0];n++){
        if(!(e.attr&0x16) && is_wav(e.name))consider(e.name);
        rc=NEXT(h,&e);
        if(rc)break;
    }
    if(LAST(h) || (rc && rc!=1))return IO_ERROR;
    if(!rc && e.name[0])consider(FIXED); /* Conventional name beyond scan limit. */
    return 0;
}
static u32 choose(u32 *error){
    int first=valid_pref(0),second=valid_pref(1);
    if(first||second){
        u32 slot=second && (!first || (int32_t)(bank.config[1].seq-bank.config[0].seq)>0);
        const Pref *p=&bank.config[slot];
        bank.seq=p->seq;bank.next_slot=slot^1;
        if(!p->name[0])return bank.persisted=0;
        for(u32 i=0;i<bank.count;i++)
            if(!cmp(bank.names[i],p->name))return bank.persisted=i+1;
        *error=MISSING;
        return 0;
    }
    return bank.count && (bank.count==1 || !cmp(bank.names[0],FIXED));
}
__attribute__((noinline)) static u32 decode(u32 index){
    Clip *clip=&bank.clips[index];
    if(clip->pcm)return 0;
    int fd=OPEN(path(bank.names[index-1]),0);
    if(fd<0)return MISSING;
    Format f;
    u32 n=parse(fd,&f);
    u32 status=BAD_WAV;
    int16_t *pcm=0;
    if(n){
        u32 frames=n/f.stride;
        u32 count=(u32)(((u64)frames*RATE)/f.rate);
        count=(count+1)&~1u;
        if(count<ORIGINAL/2)count=ORIGINAL/2;
        pcm=ALLOC(count*2);
        status=pcm?convert(fd,&f,n,pcm,count):NO_MEMORY;
        if(status==PUBLISHED){
            clip->rate=f.rate;clip->channels=f.channels;clip->bits=f.bits;
            clip->frames=frames;clip->bytes=count*2;
        }
    }
    if(CLOSE(fd))status=IO_ERROR;
    if(status==PUBLISHED){
        clip->pcm=(u64)pcm;
        return 0;
    }
    if(pcm)FREE(pcm);
    return status;
}
static void finish(u32 error){
    volatile Receipt *s=&sound_state;
    if(error){
        s->status=error;
    }else{
        const Clip *c=&bank.clips[bank.target];
        s->rate=c->rate;s->channels=c->channels;s->bits=c->bits;
        s->frames=c->frames;s->bytes=c->bytes;s->pcm=c->pcm;
        s->status=bank.target?ACTIVE:!bank.persisted?FACTORY:bank.count?AMBIGUOUS:MISSING;
        SET(bank.current,bank.target);
    }
    bank.staged=0;
    SET(bank.error,error);
    SET(bank.request,0);
    SET(bank.ready,1);
}
static void publish_pointer(const Clip *c){
    bank.expected=c->pcm;
    bank.expected_head=bank.target?c->pcm:bank.factory_head;
    SET(bank.table[1].pcm,bank.expected_head);
    SET(bank.table[3].pcm,c->pcm);
    tail_level(bank.table,bank.target);
}
static void publish_length(const Clip *c){
    bank.length=c->bytes;
    bank.head_length=bank.target?c->bytes:HEAD;
    SET(bank.table[1].bytes,(u64)bank.head_length);
    SET(bank.table[3].bytes,(u64)c->bytes);
}
/* The request builder reads pointer and length separately. At each service
 * boundary either pointer is valid for the shorter length. Grow only on the
 * next tick after swapping pointers, and shrink a tick before swapping back.
 * Each exposed buffer remains immutable for this whole boot. */
static void begin(u32 index,int save){
    if(!owns_drive()){finish(NO_VOLUME);return;}
    if(!owns_table()){finish(TABLE_CHANGED);return;}
    u32 error=decode(index);
    if(!error && !owns_table())error=TABLE_CHANGED;
    if(!error && save)error=save_choice(index);
    if(!error && !owns_table())error=TABLE_CHANGED;
    if(!error && !owns_drive())error=NO_VOLUME;
    if(error){finish(error);return;}
    bank.target=index;
    const Clip *c=&bank.clips[index];
    if(index==sound_current()){finish(0);return;}
    /* Factory and a padded short WAV may both be 5400 bytes in slot 3.
     * Always shorten the 2400-byte head before restoring its pointer. */
    if(!index || c->bytes<bank.length){
        publish_length(c);
        bank.staged=1;
    }else{
        publish_pointer(c);
        /* In a settled custom choice both lengths match. The original
         * head alone is always shorter than every padded custom clip. */
        if(c->bytes==bank.head_length){finish(0);return;}
        bank.staged=2;
    }
    sound_state.pcm=c->pcm;sound_state.bytes=c->bytes;
    sound_state.status=PUBLISHED;
}
static void initialize(void){
    volatile Sample *t=TABLE;
    if(!t){
        if(++sound_state.ticks>=30)finish(TIMEOUT);
        return;
    }
    if(((u64)t&7) || (u64)t<0x10000 || (u64)t>0x5ffffe20){finish(TABLE_CHANGED);return;}
    bank.table=t;bank.drive=volume_receipt[5];
    sound_state.drive=bank.drive;sound_state.table=(u64)t;
    if(!owns_drive()){finish(NO_VOLUME);return;}
    for(u32 i=1;i<sizeof(ROOT);i++)bank.path[i]=ROOT[i];
    bank.path[0]=(char)bank.drive;
    bank.expected=t[3].pcm;bank.length=ORIGINAL;
    bank.expected_head=bank.factory_head=t[1].pcm;
    bank.factory_tail=t[2].pcm;bank.head_length=HEAD;
    if(!bank.factory_head || !bank.factory_tail || !bank.expected || !owns_table()){
        finish(TABLE_CHANGED);return;
    }
    bank.clips[0]=(Clip){bank.expected,ORIGINAL,RATE,1,16,ORIGINAL/2};
    bank.persisted=~0u;
    int result=scan();
    if(result==IO_ERROR){bank.count=0;finish(IO_ERROR);return;}
    u32 error=0;
    u32 index=choose(&error);
    if(error){finish(error);return;}
    if(index)begin(index,0);else finish(0);
}
/* Resolve files on the existing storage task. Under fast navigation consume
 * only the newest request. A busy speaker may delay it for up to 2.5 s. */
static void audition(void){
    u32 token=GET(offered);
    if(!token || token==handled || !sound_preview_valid(token))return;
    u32 i=(token&15)-1;
    if(i>bank.count || !owns_drive() || !owns_table()) {handled=token;return;}
    if(busy_token!=token) {busy_token=token;retries=0;}
    if(decode(i) || !sound_preview_valid(token) || !owns_table() || !owns_drive()){
        handled=token;return;
    }
    const Clip *clip=&bank.clips[i];
    int queued=snd_preview_play(clip->pcm,clip->bytes,token);
    if(queued || ++retries>=25)handled=token;
}
int sound_tick(void *service,u32 now){
    if(bank.staged){
        if(!owns_table()){finish(TABLE_CHANGED);}
        else{
            const Clip *c=&bank.clips[bank.target];
            if(bank.staged==1)publish_pointer(c);else publish_length(c);
            finish(0);
        }
    }else if(!GET(bank.ready)){
        initialize();
    }else{
        u32 cmd=GET(bank.request);
        if(cmd)begin(cmd-1,1);
        else {
            if(sound_current() && owns_table())tail_level(bank.table,1);
            audition();
        }
    }
    return photo_service_tick(service,now);
}
