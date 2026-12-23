/* Streaming CUBE reader, GPR-only. No libc, task, wait or full-text allocation. */
#include "cube.h"
typedef struct {CubeRead read;void *context;uint32_t at,end;int error;char bytes[4096];} Input;
static int get(Input *s){
    if(s->at==s->end){int n=s->read(s->context,s->bytes,sizeof(s->bytes));
        if(n<=0){if(n<0)s->error=CUBE_IO;return -1;}s->at=0;s->end=(uint32_t)n;}
    return (uint8_t)s->bytes[s->at++];
}
static int line(Input *s,char *p,uint32_t max){
    uint32_t n=0;int c;
    while((c=get(s))>=0&&c!='\n'){
        if(c=='\r')continue;
        if(n+1>=max){s->error=CUBE_FORMAT;return -1;}p[n++]=(char)c;
    }
    p[n]=0;return c<0&&!n?0:1;
}
static int space(char c){return c==' '||c=='\t';}
static const char *skip(const char *p){while(space(*p))p++;return p;}
static int word(const char **p,const char *w){
    const char *s=*p;while(*w)if(*s++!=*w++)return 0;
    if(*s&&!space(*s)&&*s!='#')return 0;*p=skip(s);return 1;
}
/* Parse signed decimal/scientific values into Q20, saturating to [-16,16].
 * This bounds arithmetic for legal but out-of-range creative LUT outputs. */
static int number(const char **input,int32_t *value){
    const char *p=skip(*input);int neg=0,point=0,seen=0,exp=0,kept=0;
    uint64_t digits=0;
    if(*p=='-'||*p=='+')neg=*p++=='-';
    for(;;p++){
        if(*p=='.'&&!point){point=1;continue;}
        if(*p<'0'||*p>'9')break;
        seen=1;
        if(!digits&&*p=='0'){if(point)exp--;continue;}
        if(kept<9){digits=digits*10+(uint32_t)(*p-'0');kept++;if(point)exp--;}
        else if(!point)exp++;
    }
    if(!seen)return 0;
    if(*p=='e'||*p=='E'){
        p++;int minus=0,e=0;if(*p=='+'||*p=='-')minus=*p++=='-';
        if(*p<'0'||*p>'9')return 0;
        while(*p>='0'&&*p<='9'){if(e<1000)e=e*10+*p-'0';p++;}
        exp+=minus?-e:e;
    }
    if(*p&&!space(*p)&&*p!='#')return 0;
    uint64_t q=digits*1048576u;
    if(exp>0){while(exp--&&q<16777216u)q*=10;}
    else {while(exp++<0&&q)q/=10;}
    if(q>16777216u)q=16777216u;
    *value=neg?-(int32_t)q:(int32_t)q;*input=skip(p);return 1;
}
static int end(const char *p){p=skip(p);return !*p||*p=='#';}
static uint32_t bits(int32_t x){
    if(x<=0)return 0;if(x>=1048576)return 0x3f800000u;
    uint32_t n=(uint32_t)x,e=127-20+23;
    while(n<0x800000u){n<<=1;e--;}
    return (e<<23)|(n&0x7fffffu);
}
int photo_cube_convert(CubeRead read,void *context,void *output,uint32_t *bytes){
    Input in={read,context,0,0,0,{0}};char text[512];uint32_t n=0,count=0,*blob=output;
    uint32_t seen_min=0,seen_max=0,started=0,first=1;int result=CUBE_OK,got;
    *bytes=0;
    while((got=line(&in,text,sizeof(text)))>0){
        const char *p=text;
        if(first&&(uint8_t)p[0]==0xef&&(uint8_t)p[1]==0xbb&&(uint8_t)p[2]==0xbf)p+=3;
        first=0;p=skip(p);if(end(p))continue;
        const char *q=p;
        if(word(&q,"TITLE")){if(started){result=CUBE_FORMAT;break;}continue;}
        q=p;
        if(word(&q,"LUT_3D_SIZE")){
            uint32_t k=0;
            while(*q>='0'&&*q<='9'){if(k>100){k=0;break;}k=k*10+(uint32_t)(*q++-'0');}
            if(n||started||!end(q)||(k!=17&&k!=33)){result=CUBE_SIZE;break;}n=k;
            blob[0]=0x54554c50u;blob[1]=0x00313043u;blob[2]=1;blob[3]=n;
            blob[4]=n*n*n*12;blob[5]=1;blob[6]=1;blob[7]=0;continue;
        }
        q=p;uint32_t minimum=word(&q,"DOMAIN_MIN");
        if(!minimum){q=p;if(!word(&q,"DOMAIN_MAX"))q=0;}
        if(q){
            if(started||(minimum?seen_min:seen_max)){result=CUBE_DOMAIN;break;}
            for(uint32_t i=0;i<3;i++){int32_t v;
                if(!number(&q,&v)||v!=(minimum?0:1048576)){result=CUBE_DOMAIN;break;}}
            if(result||!end(q)){result=CUBE_DOMAIN;break;}
            if(minimum)seen_min=1;else seen_max=1;continue;
        }
        if(!n||count==n*n*n){result=CUBE_FORMAT;break;}
        for(uint32_t i=0;i<3;i++){int32_t v;
            if(!number(&p,&v)){result=CUBE_FORMAT;break;}blob[8+count*3+i]=bits(v);}
        if(result||!end(p)){result=CUBE_FORMAT;break;}started=1;count++;
    }
    if(in.error)result=in.error;
    if(!result&&(!n||count!=n*n*n))result=CUBE_FORMAT;
    if(result)return result;
    *bytes=32+n*n*n*12;return CUBE_OK;
}
