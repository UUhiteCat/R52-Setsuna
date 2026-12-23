#include "scoped_rect.h"
const OgRectContext og_rect_default_context={.magic=OG_RECT_MAGIC,.version=OG_RECT_VERSION};
static const OgRect6 native_tft={1024,682,0,71,1024,540};
static const OgRect6 native_evf={1600,1200,0,111,1600,844};
static const OgRect6 native_evf2={1600,1200,96,229,1408,742};
static int same_rect(const OgRect6*a,const OgRect6*b){return a->canvas_w==b->canvas_w&&a->canvas_h==b->canvas_h&&a->image_x==b->image_x&&a->image_y==b->image_y&&a->image_w==b->image_w&&a->image_h==b->image_h;}
static int same_identity(const OgCcSnapshot*a,const OgCcSnapshot*b){return a->record==b->record&&a->read_index==b->read_index&&a->cap==b->cap;}
uint32_t og_rect_prepare(OgRect6*local,const OgRectContext*c){
 uintptr_t r=(uintptr_t)local,p=(uintptr_t)c;
 if(!r||!p||(r&3u)||(p&7u)||p>UINTPTR_MAX-sizeof(*c))return OG_RECT_BAD_ARGUMENT;
 size_t span=c->consumer_kind==OG_RECT_EVF?3u*sizeof(*local):sizeof(*local);
 if(r>UINTPTR_MAX-span||(r<p+sizeof(*c)&&p<r+span))return OG_RECT_BAD_ARGUMENT;
 if(c->magic!=OG_RECT_MAGIC||c->version!=OG_RECT_VERSION||c->reserved)return OG_RECT_BAD_CONTEXT;
 if(c->owned_enabled!=1u)return OG_RECT_DISABLED;
 if(c->consumer_ready!=1u||c->source_ready!=1u)return OG_RECT_NOT_READY;
 if(c->same_request_stable!=1u||!c->before.record||!same_identity(&c->before,&c->after)||!same_identity(&c->before,&c->source_request))return OG_RECT_REQUEST_UNSTABLE;
 if(c->before.cap!=54u)return OG_RECT_CAP;
 const OgRect6*native=0;uint32_t y=0,height=0;
 if(c->consumer_kind==OG_RECT_PRIMARY_TFT&&c->device==0u&&c->key==0x14u){native=&native_tft;y=1;height=680;}
 else if(c->consumer_kind==OG_RECT_EVF&&c->device==4u&&c->key==0x4014u){native=&native_evf;y=0;height=1066;}
 else if(c->consumer_kind==OG_RECT_EVF&&c->device==7u&&c->key==0x7014u){native=&native_evf2;y=130;height=940;}
 else return OG_RECT_DISPLAY;
 if(c->source_w!=2048u||c->source_h!=1360u)return OG_RECT_SOURCE;
 if(!same_rect(local,native))return OG_RECT_NATIVE_MISMATCH;
 local->image_y=y;local->image_h=height;
 if(c->consumer_kind==OG_RECT_EVF){
  for(unsigned i=1;i<3;i++)if(same_rect(local+i,native)){local[i].image_y=y;local[i].image_h=height;}
 }
 return OG_RECT_APPLIED;
}
