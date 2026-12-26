/* FW 1.3.2. Optional boot-card sound. The only caller is OGSettings after
 * RC2.16 has bound the volume and run its initial storage service. */
#include <stdint.h>
typedef uint32_t u32;
typedef uint64_t u64;
typedef struct { u64 pcm, bytes; u32 khz, bits, channels, unused; } Sample;
typedef struct {
    u32 status, ticks, rate, channels, bits, frames, bytes, drive;
    u64 pcm, table;
} Receipt;
_Static_assert(sizeof(Sample)==32 && sizeof(Receipt)==48,"FW132 layout");
#ifndef SOUND_CODEC_ONLY
extern volatile Receipt sound_state;
#endif
extern const volatile u32 volume_receipt[];
extern int photo_service_tick(void *,u32);
#define TABLE (*(volatile Sample *volatile *)0x27af10ul)
#define OPEN ((int(*)(const char *,u32))0xe115dfe0ul)
#define SEEK ((int64_t(*)(int,int64_t,u32))0xe115e760ul)
#define READ ((int64_t(*)(int,void *,u64))0xe115e2b0ul)
#define CLOSE ((int(*)(int))0xe115e160ul)
#define ALLOC ((void *(*)(u64))0xe144ba00ul)
#define FREE ((void(*)(void *))0xe144ba20ul)
enum { WAIT, MISSING, BAD_WAV, NO_MEMORY, IO_ERROR, TABLE_CHANGED, PUBLISHED, ACTIVE, TIMEOUT, AMBIGUOUS };
enum { ORIGINAL=5400, RATE=24000, BLOCK=6144, MAX_FILE=2*48000*6+65536 };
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
#ifndef SOUND_CODEC_ONLY
static int original(volatile Sample *t){
    return t[3].pcm && t[3].bytes==ORIGINAL && t[3].khz==24 && t[3].bits==16 && t[3].channels==1;
}
/* Same directory ABI as the photo LUT library. A conventional file wins;
 * otherwise accept exactly one visible WAV, keeping its original spelling. */
typedef struct { uint16_t attr,pad[3]; u64 size,time1,time2; char name[104]; } Entry;
_Static_assert(sizeof(Entry)==0x88,"directory ABI");
__attribute__((noinline,section(".sound_open")))
static int open_wav(volatile Receipt *s){
    char path[sizeof("?:/SOUND/")-1+104];
    static const char fixed[]="?:/SOUND/SHUTTER.WAV";
    enum { ROOT=sizeof("?:/SOUND/")-1 };
    for(u32 i=1;i<sizeof(fixed);i++)path[i]=fixed[i];
    path[0]=(char)volume_receipt[5];s->drive=path[0];
    if(path[0]!='A' && path[0]!='B')return -1;
    int fd=OPEN(path,0);
    if(fd>=0)return fd;
    path[ROOT]=0;
    Entry e;
    e.name[0]=0;
    uintptr_t h=((uintptr_t(*)(const char *,Entry *))0xe115ea50ul)(path,&e);
    if(!h || (h&1))return -1;
    int result=-1;
    for(u32 count=0;e.name[0];count++){
        if(count==64){result=-2;break;}
        if(!(e.attr&0x16) && e.name[0]!='.'){
            u32 n=0;
            while(n<sizeof(e.name) && e.name[n]){
                char c=e.name[n];
                if(c=='/' || c=='\\' || c==':'){n=0;break;}
                n++;
            }
            if(n>4 && n<sizeof(e.name) && e.name[n-4]=='.' &&
               (e.name[n-3]|32)=='w' && (e.name[n-2]|32)=='a' && (e.name[n-1]|32)=='v'){
                if(!result){result=-2;break;}
                for(u32 i=0;i<=n;i++)path[ROOT+i]=e.name[i];
                result=0;
            }
        }
        int rc=((int(*)(uintptr_t,Entry *))0xe115eb70ul)(h,&e);
        if(rc){if(rc!=1)result=-3;break;}
    }
    if(((int(*)(uintptr_t))0xe115ec40ul)(h))return -3;
    if(result)return result;
    fd=OPEN(path,0);
    return fd<0?-3:fd;
}
static int load(volatile Sample *t,volatile Receipt *s){
    u64 old=t[3].pcm;
    int fd=open_wav(s);
    if(fd<0)return fd==-2?AMBIGUOUS:fd==-3?IO_ERROR:MISSING;
    Format f;
    u32 n=parse(fd,&f);
    int status=BAD_WAV;
    int16_t *pcm=0;
    if(n){
        u32 frames=n/f.stride;
        u32 count=(u32)(((u64)frames*RATE)/f.rate);
        count=(count+1)&~1u;
        if(count<ORIGINAL/2)count=ORIGINAL/2;
        s->rate=f.rate;s->channels=f.channels;s->bits=f.bits;s->frames=frames;
        pcm=ALLOC(count*2);
        status=pcm?convert(fd,&f,n,pcm,count):NO_MEMORY;
        s->bytes=count*2;
    }
    if(CLOSE(fd))status=IO_ERROR;
    if(status==PUBLISHED){
        if(TABLE==t && original(t) && t[3].pcm==old){
            s->pcm=(u64)pcm;s->table=(u64)t;
            /* Stock request reads pointer and length separately. Publish
             * the fully initialized, padded buffer first. Never release it
             * after exposure to the player, even on table teardown. */
            __atomic_store_n(&t[3].pcm,(u64)pcm,__ATOMIC_RELEASE);
            return PUBLISHED;
        }
        status=TABLE_CHANGED;
    }
    if(pcm)FREE(pcm);
    return status;
}
__attribute__((noinline)) static void update(volatile Receipt *s){
    volatile Sample *t=TABLE;
    if(s->status==PUBLISHED){
        /* One existing service period later, keep the original length
         * unless the same table still owns this exact buffer. */
        if((u64)t!=s->table || !original(t) || t[3].pcm!=s->pcm){s->status=TABLE_CHANGED;return;}
        t[3].bytes=s->bytes;
        s->status=ACTIVE;
        return;
    }
    if(!t){if(++s->ticks>=30)s->status=TIMEOUT;return;}
    s->status=(((u64)t&7) || (u64)t<0x10000 || (u64)t>0x5ffffe20 || !original(t))
              ? TABLE_CHANGED : load(t,s);
}
int sound_tick(void *service,u32 now){
    u32 state=sound_state.status;
    if(state==WAIT || state==PUBLISHED)update(&sound_state);
    return photo_service_tick(service,now);
}
#endif
