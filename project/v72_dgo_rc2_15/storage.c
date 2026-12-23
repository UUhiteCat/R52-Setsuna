/* Card files only. Called by the existing OGSettings worker, no new task. */
#include "lut.h"
#include "cube.h"
#include "native_ui.h"
#include "image_worker.h"
LutState photo;
static int open_file(const char *p){return ((int(*)(const char *,uint32_t))0xe115dfe0)(p,0);}
static int create_file(const char *p){return ((int(*)(const char *))0xe115e0a0)(p);}
static int read_file(int f,void *p,uint32_t n){return (int)((int64_t(*)(int,void *,uint64_t))0xe115e2b0)(f,p,n);}
static int write_file(int f,const void *p,uint32_t n){return (int)((int64_t(*)(int,const void *,uint64_t))0xe115e4b0)(f,p,n);}
static int close_file(int f){return ((int(*)(int))0xe115e160)(f);}
static int remove_file(const char *p){return ((int(*)(const char *))0xe115e6a0)(p);}
static void *allocate(uint32_t n){return ((void *(*)(uint64_t))0xe144ba00)(n);}
static void release(void *p){((void(*)(void *))0xe144ba20)(p);}
static void clear(void *p,uint32_t n){uint8_t *d=p;while(n--)*d++=0;}
static int read_all(int fd,void *p,uint32_t n){
    uint8_t *b=p;uint32_t at=0;
    while(at<n){int k=read_file(fd,b+at,n-at);if(k<=0||(uint32_t)k>n-at)return 0;at+=(uint32_t)k;}
    return 1;
}
int photo_card_load(const char *name,void *p,uint32_t n){
    int fd=open_file(name);if(fd<0)return 0;
    int good=read_all(fd,p,n);uint8_t extra;
    if(good&&read_file(fd,&extra,1)!=0)good=0;
    if(close_file(fd))good=0;return good;
}
uint32_t photo_card_crc(const void *p,uint32_t n){
    uint32_t c=~0u;const uint8_t *s=p;
    while(n--){c^=*s++;for(unsigned i=0;i<8;i++)c=(c>>1)^(0xedb88320u&(0u-(c&1)));}
    return ~c;
}
#define load_file photo_card_load
int photo_card_save(const char *name,const void *data,uint32_t bytes){
    int fd=open_file(name);
    if(fd>=0){close_file(fd);if(remove_file(name))return 0;}
    fd=create_file(name);int good=fd>=0;uint32_t done=0;
    while(good&&done<bytes){int n=write_file(fd,(const uint8_t *)data+done,bytes-done);
        if(n<=0||(uint32_t)n>bytes-done){good=0;break;}done+=(uint32_t)n;}
    if(fd>=0&&close_file(fd))good=0;
    return good;
}
typedef struct {char filename[PLUT_FILENAME];int32_t ev,saturation,contrast;} ProfileRow;
typedef struct {
    uint32_t magic,format,generation,count;
    char selected[PLUT_FILENAME];ProfileRow rows[PLUT_MAX];uint32_t crc;
} ProfileFile;
typedef struct {char filename[PLUT_FILENAME];uint32_t grid,payload,file_bytes,reserved;} CatalogRow;
typedef struct {char magic[8];uint32_t version,count,stride,bytes,reserved[2];CatalogRow rows[PLUT_MAX];} Catalog;
/* Native FW132 callers allocate 0x88 bytes. Name starts at +0x20. */
typedef struct {uint16_t attributes,pad[3];uint64_t size,time1,time2;char name[104];} DirEntry;
_Static_assert(sizeof(ProfileFile)==2516,"filename CFG format");
_Static_assert(sizeof(CatalogRow)==80,"filename CAT row");
_Static_assert(sizeof(DirEntry)==0x88,"FW132 directory ABI");
static void copy(void *d,const void *s,uint32_t n){uint8_t *a=d;const uint8_t *b=s;for(uint32_t i=0;i<n;i++)a[i]=b[i];}
static uint32_t length(const char *s,uint32_t max){uint32_t n=0;while(n<max&&s[n])n++;return n;}
static uint32_t lower(uint32_t c){return c>='A'&&c<='Z'?c+32:c;}
static int compare(const char *a,const char *b){
    for(;;a++,b++){uint32_t x=(uint8_t)*a,y=(uint8_t)*b;if(x!=y)return x<y?-1:1;if(!x)return 0;}
}
/* Extension recognition is format handling; identities above remain exact. */
static int extension(const char *a,const char *b){
    for(;;a++,b++){uint32_t x=lower((uint8_t)*a),y=lower((uint8_t)*b);if(x!=y)return x<y?-1:1;if(!x)return 0;}
}
int photo_lut_imported(const char *cube){
    uint32_t n=length(cube,PLUT_FILENAME);
    if(n<6||n==PLUT_FILENAME||extension(cube+n-5,".cube"))return 0;
    char name[PLUT_FILENAME];copy(name,cube,n-5);copy(name+n-5,".BIN",5);
    for(uint32_t i=0;i<PLUT_CAPACITY;i++)if((photo.present&(1u<<i))&&!compare(name,photo.assets[i].filename))return 1;
    return 0;
}
static int same_bytes(const void *a,const void *b,uint32_t n){
    const uint8_t *x=a,*y=b;for(uint32_t i=0;i<n;i++)if(x[i]!=y[i])return 0;return 1;
}
static int same_file(const char *name,const void *data,uint32_t bytes){
    int fd=open_file(name);if(fd<0)return 0;
    uint8_t buf[128];uint32_t at=0;int equal=1;
    while(at<bytes){uint32_t n=bytes-at;if(n>sizeof(buf))n=sizeof(buf);
        if(!read_all(fd,buf,n)||!same_bytes(buf,(const uint8_t *)data+at,n)){equal=0;break;}at+=n;}
    if(equal&&read_file(fd,buf,1)!=0)equal=0;
    if(close_file(fd))equal=0;return equal;
}
static int float_to_fixed(uint32_t *v,uint32_t n){
    for(uint32_t i=0;i<n;i++){
        uint32_t x=v[i];if(x>0x3f800000u)return 0;
        uint32_t e=(x>>23)&255,m=(x&0x7fffffu)|0x800000u;
        v[i]=e<107?0:e<=130?(m>>(130-e)):(m<<(e-130));
    }
    return 1;
}
static int load_entry(const DirEntry *entry){
    if(entry->attributes&0x10)return 1;
    uint32_t len=length(entry->name,PLUT_FILENAME);
    if(len<5||len==PLUT_FILENAME||extension(entry->name+len-4,".BIN"))return 1;
    uint32_t slot=photo.count;
    if(slot==PLUT_CAPACITY){
        slot=0;
        for(uint32_t i=1;i<PLUT_CAPACITY;i++)if(compare(photo.assets[i].filename,photo.assets[slot].filename)>0)slot=i;
        if(compare(entry->name,photo.assets[slot].filename)>=0)return 1;
    }
    char path[sizeof(PLUT_CACHE)+PLUT_FILENAME];copy(path,PLUT_CACHE,sizeof(PLUT_CACHE)-1);copy(path+sizeof(PLUT_CACHE)-1,entry->name,len+1);
    uint32_t header[8];int fd=open_file(path);if(fd<0)return 1;
    int good=read_all(fd,header,32);
    if(!good||header[0]!=0x54554c50u||header[1]!=0x00313043u||header[2]!=1||
       (header[3]!=17&&header[3]!=33)||header[4]!=header[3]*header[3]*header[3]*12||
       header[5]!=1||header[6]!=1||entry->size!=(uint64_t)header[4]+32){close_file(fd);return 1;}
    /* Only an over-capacity, manually populated Cache needs this pass: do not
     * replace the last valid slot with a malformed earlier-sorting file. */
    if(photo.count==PLUT_CAPACITY){
        uint32_t scratch[128],left=header[4];
        while(good&&left){uint32_t n=left>sizeof(scratch)?sizeof(scratch):left;
            good=read_all(fd,scratch,n)&&float_to_fixed(scratch,n/4);left-=n;}
        if(close_file(fd))good=0;if(!good)return 1;
        fd=open_file(path);if(fd<0)return 1;
        if(!read_all(fd,header,32)){close_file(fd);return 1;}
    }
    uint32_t *data=(uint32_t *)(photo.pool+slot*PLUT_SLOT_BYTES);
    copy(data,header,32);good=read_all(fd,data+8,header[4]);if(close_file(fd))good=0;
    if(!good||!float_to_fixed(data+8,header[4]/4)){
        if(photo.count==PLUT_CAPACITY){photo.error=5;return 0;}return 1;
    }
    if(photo.count<PLUT_CAPACITY)photo.count++;
    LutAsset *a=&photo.assets[slot];clear(a,sizeof(*a));
    a->grid=header[3];a->bytes=header[4];a->rgb=data+8;
    copy(a->filename,entry->name,len);copy(a->name,entry->name,len-4);return 1;
}
static int scan_directory(void){
    DirEntry entry;clear(&entry,sizeof(entry));
    uintptr_t handle=((uintptr_t(*)(const char *,DirEntry *))0xe115ea50)(PLUT_CACHE,&entry);
    /* Same invalid-handle convention as native FW132 callers. An invalid
     * directory read is not an instruction to erase the saved profiles. */
    if(!handle||(handle&1u)){photo.error=1;return 0;}
    int good=1;
    while(entry.name[0]){
        if(!load_entry(&entry)){good=0;break;}
        int next=((int(*)(uintptr_t,DirEntry *))0xe115eb70)(handle,&entry);
        if(next){if(next!=1){photo.error=2;good=0;}break;}
    }
    if(((int(*)(uintptr_t))0xe115ec40)(handle)){photo.error=2;good=0;}
    return good;
}
uint32_t photo_slot(uint32_t index){return index<=photo.count?photo.order[index]:0;}
uint32_t photo_selected_index(void){
    uint32_t slot=photo.request&63u;
    for(uint32_t i=0;i<=photo.count;i++)if(photo.order[i]==slot)return i;
    return 0;
}
static void update_options(void){
    uint32_t count=0;photo.order[0]=0;photo.options[0]=(LutOption){0,0,"Off (Canon)",0,0};
    for(uint32_t slot=0;slot<PLUT_CAPACITY;slot++)if(photo.present&(1u<<slot)){
        uint32_t pos=count;
        while(pos&&compare(photo.assets[photo.order[pos]-1].filename,photo.assets[slot].filename)>0){
            photo.order[pos+1]=photo.order[pos];pos--;}
        photo.order[pos+1]=slot+1;count++;
    }
    for(uint32_t i=1;i<=count;i++)photo.options[i]=(LutOption){i,0,photo.assets[photo.order[i]-1].name,0,0};
    photo.count=count;
}
static void update_catalog(void){
    Catalog c;clear(&c,sizeof(c));copy(c.magic,"PLUTCAT2",8);
    c.version=2;c.count=photo.count;c.stride=sizeof(CatalogRow);c.bytes=c.count*c.stride;
    for(uint32_t i=0;i<photo.count;i++){
        LutAsset *a=&photo.assets[photo_slot(i+1)-1];
        copy(c.rows[i].filename,a->filename,PLUT_FILENAME);
        c.rows[i].grid=a->grid;c.rows[i].payload=a->bytes;
        c.rows[i].file_bytes=a->bytes+32;
    }
    uint32_t bytes=32+c.bytes;
    if(!same_file(PLUT_DIR "PHOTO_LUT.CAT",&c,bytes)&&!photo_card_save(PLUT_DIR "PHOTO_LUT.CAT",&c,bytes))photo.error=9;
}
static int profile_valid(const ProfileFile *p){
    if(p->magic!=0x314c5052u||p->format!=0x00710002u||p->count>PLUT_MAX||
       p->selected[PLUT_FILENAME-1]||p->crc!=photo_card_crc(p,sizeof(*p)-4))return 0;
    for(uint32_t i=0;i<p->count;i++)if(p->rows[i].filename[PLUT_FILENAME-1]||
        p->rows[i].ev< -9||p->rows[i].ev>9||p->rows[i].saturation< -4||p->rows[i].saturation>4||
        p->rows[i].contrast< -4||p->rows[i].contrast>4)return 0;
    return 1;
}
static int profiles_match(const ProfileFile *p){
    if(p->count!=photo.count)return 0;
    uint32_t index=photo.request&63u;
    if(compare(p->selected,index?photo.assets[index-1].filename:""))return 0;
    for(uint32_t i=0;i<photo.count;i++){
        uint32_t slot=photo_slot(i+1)-1;
        LutSelection s=photo_unpack(photo.profiles[slot]);const ProfileRow *r=&p->rows[i];
        if(compare(r->filename,photo.assets[slot].filename)||r->ev!=s.ev||r->saturation!=s.saturation||r->contrast!=s.contrast)return 0;
    }
    return 1;
}
static int restore_profiles(void){
    ProfileFile a,b,*p=0;
    int av=load_file(PLUT_DIR "PLPF0.CFG",&a,sizeof(a))&&profile_valid(&a);
    int bv=load_file(PLUT_DIR "PLPF1.CFG",&b,sizeof(b))&&profile_valid(&b);
    if(av&&(!bv||(int32_t)(a.generation-b.generation)>0)){p=&a;photo.slot=0;}
    else if(bv){p=&b;photo.slot=1;}
    photo.request=photo_pack(0,0,0,0);
    if(!p)return 1;
    photo.generation=p->generation;
    for(uint32_t i=0;i<photo.count;i++){
        for(uint32_t j=0;j<p->count;j++)if(!compare(photo.assets[i].filename,p->rows[j].filename)){
            const ProfileRow *r=&p->rows[j];photo.profiles[i]=photo_pack(i+1,r->ev,r->saturation,r->contrast);break;
        }
        if(!compare(photo.assets[i].filename,p->selected))photo.request=photo.profiles[i];
    }
    return !profiles_match(p);
}
static void save_profiles(void){
    uint32_t rev=photo.revision;ProfileFile p;clear(&p,sizeof(p));
    p.magic=0x314c5052u;p.format=0x00710002u;p.generation=photo.generation+1;p.count=photo.count;
    uint32_t index=photo.request&63u;
    if(index)copy(p.selected,photo.assets[index-1].filename,PLUT_FILENAME);
    for(uint32_t i=0;i<photo.count;i++){
        uint32_t slot=photo_slot(i+1)-1;
        LutSelection s=photo_unpack(photo.profiles[slot]);ProfileRow *r=&p.rows[i];
        copy(r->filename,photo.assets[slot].filename,PLUT_FILENAME);r->ev=s.ev;r->saturation=s.saturation;r->contrast=s.contrast;
    }
    p.crc=photo_card_crc(&p,sizeof(p)-4);
    uint32_t slot=photo.slot^1u;
    if(photo_card_save(slot?PLUT_DIR "PLPF1.CFG":PLUT_DIR "PLPF0.CFG",&p,sizeof(p))){photo.generation=p.generation;photo.slot=slot;}
    else photo.error=10;
    photo.saved_revision=rev;
}
int photo_storage_boot(void){
    photo.request=photo_pack(0,0,0,0);
    photo.options[0]=(LutOption){0,0,"Off (Canon)",0,0};
    photo.pool=allocate(PLUT_CAPACITY*PLUT_SLOT_BYTES);
    if(!photo.pool){photo.error=7;goto fail;}
    if(!scan_directory())goto fail;
    for(uint32_t i=0;i<photo.count;i++){
        photo.present|=1u<<i;
        photo.profiles[i]=photo_pack(i+1,0,0,0);
    }
    update_options();
    {
        photo.curves=allocate(32776);photo.baseline=allocate(PLUT_WORDS*4);
        if(!photo.curves||!photo.baseline){photo.error=7;goto fail;}
        if(!load_file(PLUT_DIR "PLUTXFER.BIN",photo.curves,32776)||!float_to_fixed(photo.curves,8194)){
            photo.error=8;goto fail;
        }
    }
    update_catalog();photo.saved_revision=0;photo.revision=(uint32_t)restore_profiles();
    if(photo.revision)save_profiles();return 1;
fail:
    if(photo.pool)release(photo.pool);photo.pool=0;
    if(photo.curves)release(photo.curves);if(photo.baseline)release(photo.baseline);
    *(volatile uintptr_t *)&photo.curves=0;*(volatile uintptr_t *)&photo.baseline=0;photo.count=0;photo.present=0;return 0;
}
static void manage_tick(void);
void photo_storage_tick(void){
    manage_tick();
    if(photo.ready&&photo.revision!=photo.saved_revision&&photo_selection_settled())save_profiles();
}

/* Menu import fills a vacant fixed slot through the existing OGSettings worker.
 * Deletion returns its slot to the free set; no per-import heap allocation. */
#define LIB_PAGE 32u
typedef struct {
    char names[LIB_PAGE][PLUT_FILENAME],after[PLUT_FILENAME];
    LutOption options[LIB_PAGE+3];
    uint32_t count,more,mode;
} LibraryMenu;
static LibraryMenu *library;
static volatile uint32_t manage_job;
static uint32_t manage_mode;
static char manage_name[PLUT_FILENAME];
static const char *manage_text="Select a file";
int photo_manage_busy(void){return manage_job!=0;}
int photo_manage_named(uint32_t mode,const char *name){
    if(!photo.ready||manage_job||(mode!=3&&mode!=4)||!name)return 0;
    uint32_t n=length(name,PLUT_FILENAME);
    if(!n||n>=PLUT_FILENAME)return 0;
    clear(manage_name,sizeof(manage_name));copy(manage_name,name,n);
    manage_mode=mode;manage_job=mode;return 1;
}
const char *photo_manage_status(void){return manage_job?"Working...":manage_text;}
const LutOption *photo_manage_options(uint32_t *count){
    static LutOption fallback={0,0,"Refresh library",0,0};
    if(!library||manage_job){fallback.text=photo_manage_status();*count=1;return &fallback;}
    library->options[0]=(LutOption){0,0,manage_text,0,0};
    for(uint32_t i=0;i<library->count;i++)library->options[i+1]=(LutOption){i+1,0,library->names[i],0,0};
    uint32_t n=library->count+1;
    if(library->more)library->options[n++]=(LutOption){33,0,"Next page",0,0};
    if(library->after[0])library->options[n++]=(LutOption){34,0,"First page",0,0};
    *count=n;return library->options;
}
int photo_manage_start(uint32_t mode,uint32_t value){
    if(!photo.ready||manage_job||mode<3||mode>4)return 0;
    manage_mode=mode;
    if(!library||library->mode!=mode||!value||value==34){manage_job=1;return 1;}
    if(value==33&&library->more){manage_job=2;return 1;}
    if(value>library->count)return 0;
    copy(manage_name,library->names[value-1],PLUT_FILENAME);manage_job=mode;return 1;
}
static int list_library(void){
    library->count=0;library->more=0;library->mode=manage_mode;
    if(manage_mode==4){
        for(uint32_t i=0;i<photo.count;i++)copy(library->names[library->count++],photo.assets[photo_slot(i+1)-1].filename,PLUT_FILENAME);
        return 1;
    }
    DirEntry entry;clear(&entry,sizeof(entry));
    uintptr_t h=((uintptr_t(*)(const char *,DirEntry *))0xe115ea50)(PLUT_LIBRARY,&entry);
    if(!h||(h&1u))return 0;
    int ok=1;
    while(entry.name[0]){
        uint32_t n=length(entry.name,PLUT_FILENAME);
        if(!(entry.attributes&0x10)&&n>=6&&n<PLUT_FILENAME&&!extension(entry.name+n-5,".cube")&&compare(entry.name,library->after)>0){
            uint32_t pos=0;while(pos<library->count&&compare(library->names[pos],entry.name)<0)pos++;
            if(library->count==LIB_PAGE)library->more=1;else library->count++;
            if(pos<LIB_PAGE){
                for(uint32_t j=library->count-1;j>pos;j--)copy(library->names[j],library->names[j-1],PLUT_FILENAME);
                clear(library->names[pos],PLUT_FILENAME);copy(library->names[pos],entry.name,n);
            }
        }
        int r=((int(*)(uintptr_t,DirEntry *))0xe115eb70)(h,&entry);
        if(r){if(r!=1)ok=0;break;}
    }
    if(((int(*)(uintptr_t))0xe115ec40)(h))ok=0;
    if(!ok){library->count=0;library->more=0;}return ok;
}
static int cube_read(void *context,void *data,uint32_t bytes){return read_file((int)(uintptr_t)context,data,bytes);}
static void make_path(char *path,const char *root,const char *name){
    uint32_t n=length(root,80);copy(path,root,n);copy(path+n,name,length(name,PLUT_FILENAME)+1);
}
static const char *import_cube(void){
    if(photo.count==PLUT_CAPACITY)return "16/16 full: delete a BIN first";
    if(photo_lut_imported(manage_name))return "BIN exists: delete it first";
    char source[96],target[96],name[PLUT_FILENAME];
    clear(name,sizeof(name));uint32_t len=length(manage_name,PLUT_FILENAME);
    copy(name,manage_name,len-5);copy(name+len-5,".BIN",5);
    make_path(source,PLUT_LIBRARY,manage_name);make_path(target,PLUT_CACHE,name);
    int fd=open_file(target);if(fd>=0){close_file(fd);return "Cache name collision";}
    fd=open_file(source);if(fd<0)return "Cannot open CUBE";
    uint32_t slot=0;while(photo.present&(1u<<slot))slot++;
    void *data=photo.pool+slot*PLUT_SLOT_BYTES;uint32_t bytes=0;
    int result=photo_cube_convert(cube_read,(void *)(uintptr_t)fd,data,&bytes);
    if(close_file(fd)&&!result)result=CUBE_IO;
    if(result){
        return result==CUBE_DOMAIN?"DOMAIN must be 0..1":result==CUBE_SIZE?"Use 17 or 33 point 3D CUBE":
            "Invalid CUBE or read error";}
    if(!photo_card_save(target,data,bytes)){remove_file(target);return "BIN write failed";}
    uint32_t *words=data;float_to_fixed(words+8,(bytes-32)/4);
    LutAsset *asset=&photo.assets[slot];
    clear(asset,sizeof(*asset));asset->grid=words[3];asset->bytes=bytes-32;asset->rgb=words+8;
    copy(asset->filename,name,PLUT_FILENAME);copy(asset->name,name,len-5);
    photo.profiles[slot]=photo_pack(slot+1,0,0,0);photo.present|=1u<<slot;
    update_options();photo.request=photo.profiles[slot];photo.revision++;photo_image_request_changed();
    update_catalog();save_profiles();return "Imported and selected";
}
static const char *delete_bin(void){
    uint32_t slot;
    for(slot=0;slot<PLUT_CAPACITY;slot++)if((photo.present&(1u<<slot))&&!compare(photo.assets[slot].filename,manage_name))break;
    if(slot==PLUT_CAPACITY)return "BIN is no longer loaded";
    char path[96];make_path(path,PLUT_CACHE,manage_name);
    if(remove_file(path))return "BIN delete failed";
    if((photo.request&63u)==slot+1)photo.request=photo_pack(0,0,0,0);
    photo.present&=~(1u<<slot);photo.profiles[slot]=0;photo.revision++;photo_image_request_changed();
    update_options();update_catalog();save_profiles();return "BIN deleted; CUBE kept";
}
static void manage_tick(void){
    uint32_t job=manage_job;if(!job)return;
    if(!library){library=allocate(sizeof(*library));if(library)clear(library,sizeof(*library));}
    if(!library){manage_text="Not enough memory";manage_job=0;photo_ui_notify();return;}
    if(job==1)library->after[0]=0;
    if(job==2)copy(library->after,library->names[library->count-1],PLUT_FILENAME);
    if(job<=2){
        if(!list_library())manage_text="Cannot read Library folder";
        else manage_text=library->count?(manage_mode==3?"Select CUBE to import":"Select BIN to delete"):
            (manage_mode==3?"No CUBE files (refresh)":"No imported BINs");
    }else{
        manage_text=job==3?import_cube():delete_bin();
        list_library();
    }
    manage_job=0;
    photo_ui_notify();
}
