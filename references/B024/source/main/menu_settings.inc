/* B024: two real TextMenu rows in Canon's orange Drive page (category2C).
 * DC already owns seven row pairs. Reuse rows11/12 and their native styling.
 * The stock model accepts only ROM function IDs: the two extra display slots
 * use existing Drive IDs for layout/availability/remembered-menu-position.
 * Every activation of the extra row IDs is consumed here, before CFn dispatch.
 * No Canon property is used to store either buffer setting. All changes remain
 * RAM-only. Stock rows9/10 and every other category retain their handlers.
 * Button callbacks change owned state, retain Canon touch handling, and post
 * a coalesced queued event. No custom graphics runs in an input callback.
 * Widget configuration and redraw happen only in the existing CtrlSrv client. */
typedef u64 (*speed_dialog_fn)(void *,void *,u32,u32,void *,void *);
enum { SETTINGS_EVENT=0x1f240001u, DRIVE_CATEGORY=0x2c };
static volatile struct {
 u64 window,source,items[2];
 u32 ready,editing,row,draft,dirty,queued,attached,changes;
 u32 stage,last_event,last_arg,last_focus,refreshes,failures,post_status,touch_action;
 u32 pending_focus,release_set,release_menu,inside;
 u32 events[16],events_written;
} settings_ui;
static u32 speed_menu_open(void){u64 w=*(volatile u64 *)0x26b7c0;return w>3&&!(w&1);}
static u32 drive_page(void){
 volatile u32 *rows=(volatile u32 *)0x265140;
 return *(volatile u32 *)0x10fd70==DRIVE_CATEGORY&&rows[0]==0x80000096u&&rows[2]==0x80000097u;
}
static u32 drive_focus(u64 window){
 u64 node=*(volatile u64 *)(window+0x88);
 return node>3&&!(node&1)?*(volatile unsigned short *)node:0;
}
static u32 extra_row(u32 id){return id==11||id==12||id==4||id==5;}
static u32 row_id(u32 id){return id==4||id==5?id+7:id;}
static void settings_queue(void){
 settings_ui.dirty=1;
 if(settings_ui.queued)return;
 settings_ui.queued=1;
 /* Native non-asserting PostMsg; data is resident for the whole boot. */
 u32 r=CALL(0xe0b82ef0,u32 (*)(u32,u32,void *))(SETTINGS_EVENT,0,(void *)&settings_ui);
 settings_ui.post_status=r;if(r)settings_ui.queued=0;
}
static u32 settings_step(u32 row,u32 value,int direction){
 if(row==1){int p=(int)value;if(p<40||p>90||p%10)p=50;
  p+=10*direction;if(p<40)p=40;if(p>90)p=90;return (u32)p;}
 static const u32 values[]={0,1,2,3,4,5,6,8,10,12,15};
 int index=0;for(int i=0;i<11;i++)if(values[i]==value)index=i;
 index+=direction;if(index<0)index=0;if(index>10)index=10;return values[index];
}
static void settings_select(u32 id){
 id=row_id(id);u32 row=id-11;if(row>1)return;
 settings_ui.pending_focus=id;
 if(settings_ui.editing&&settings_ui.row==row){
  if(row)recovery_percent=settings_ui.draft;else drain_fps=settings_ui.draft;
  settings_ui.changes++;settings_ui.editing=0;
 }else{
  settings_ui.row=row;settings_ui.draft=row?recovery_percent:valid_drain_fps();settings_ui.editing=1;
 }
 settings_queue();
}
static int settings_direction(u32 event){
 /* Exact native menu direction sets from E0838ED0, plus horizontal arrows
  * while editing. Outside edit mode native navigation remains untouched. */
 if(event==0x809)return -1;if(event==0x80b)return 1;
 if(event<0x80d||event>0x829)return 0;
 u32 bit=1u<<(event-0x80d);
 if(bit&0x01028081u)return -1;if(bit&0x10014204u)return 1;return 0;
}
u64 buffer_drive_dialog(void *window,void *context,u32 event,u32 arg,void *data,void *aux){
 /* Broadcast continues to our queued client; never post another copy here. */
 if(event==SETTINGS_EVENT&&data==(void *)&settings_ui)return 1;
 settings_ui.last_event=event;settings_ui.last_arg=arg;
 settings_ui.events[settings_ui.events_written++&15]=event;
 if(event==0x804||event==0x102000fd){
  settings_ui.ready=0;settings_ui.editing=0;settings_ui.pending_focus=0;
 }
 if(settings_ui.ready&&settings_ui.window==(u64)window&&drive_page()){
  u32 focus=drive_focus((u64)window);settings_ui.last_focus=focus;
  if(event==0x83c&&settings_ui.release_set){settings_ui.release_set=0;return 0;}
  if(event==0x83e&&settings_ui.release_menu){settings_ui.release_menu=0;return 0;}
  if(settings_ui.editing){
   int direction=settings_direction(event);
   if(direction){settings_ui.draft=settings_step(settings_ui.row,settings_ui.draft,direction);settings_queue();return 0;}
   if(event==0x83d){settings_ui.editing=0;settings_ui.release_menu=1;settings_queue();return 0;}
  }
  if((event==0x83b||event==0x815)&&extra_row(focus)){
   settings_ui.release_set=event==0x83b;settings_select(focus);return 0;
  }
  if(extra_row(event)){
   u32 id=row_id(event);
   if(!data)settings_select(id);
   else{
    /* Same native touch state machine used by the stock page. Its return1
     * means activate; return2/3 means focus. Its native touch highlight is
     * preserved; it cannot open a page or allocate our own graphics. */
    u64 ctrl=0x26a530+0x30;
    if(CALL(0xe083aaf0,u32 (*)(u32))(CALL(0xe067c9c0,u32 (*)(u32))(0x304))==1)ctrl=0x26a530+8;
    u64 fn=*(volatile u64 *)(ctrl+0x20);
    u32 action=fn?CALL(fn,u32 (*)(u32,u32,u32,void *))(focus,event,arg,(void *)ctrl):0;
    settings_ui.touch_action=action;
    if(action==1)settings_select(id);
    else if(action==2||action==3){settings_ui.pending_focus=id;settings_queue();}
   }
   return 0; /* Never open either proxy CFn from an added row. */
  }
  /* INFO/help for a proxy row must not describe its stock CFn. */
  if(extra_row(focus)&&(event==0x1000000e||event==0x1000000f))return 0;
 }
 u64 r=CALL(0xe08b67a0,speed_dialog_fn)(window,context,event,arg,data,aux);
 /* Existing activation/property handling may rebuild the page. The queued
  * refresh will recheck the live window and category before touching it. */
 if(event!=0x804&&event!=0x102000fd&&drive_page())settings_queue();
 return r;
}
static u32 setting_attr(u64 window,u32 id,u32 attr,const void *p,u32 n){
 u32 r=CALL(0xe0b85a80,u32 (*)(void *,u32,const void *,u32,u32))((void *)window,attr,p,n,id);
 if(r)settings_ui.failures++;return r;
}
static void setting_word(u64 window,u32 id,u32 attr,u32 value){setting_attr(window,id,attr,&value,4);}
static u64 settings_item(u64 window,u32 id){
 u64 w=CALL(0xe0b85cf0,u64 (*)(void *,u32))((void *)window,id);
 if(w<=3||(w&1)||*(volatile u64 *)w!=0xe2cf5fb8)return 0;
 u64 p=*(volatile u64 *)(w+8);return p>3&&!(p&1)?p:0;
}
static u32 settings_text(u64 window,u32 row,u32 offset,u32 attr,const char *s,u32 n){
 u64 item=settings_item(window,11+row);if(!item)return 0;
 const volatile char *current=(const volatile char *)(item+offset);
 u32 same=1;for(u32 i=0;i<n;i++)if(current[i]!=s[i]){same=0;break;}
 if(same)return 0;
 setting_attr(window,11+row,attr,s,n);return 1;
}
static u32 settings_value(u64 window,u32 row){
 u32 v=settings_ui.editing&&settings_ui.row==row?settings_ui.draft:row?recovery_percent:valid_drain_fps();
 char s[32],*p=s;u32 editing=settings_ui.editing&&settings_ui.row==row;
 if(editing)p=label(p,"<");
 if(row){p=decimal(p,(int)v);p=label(p,"%");}
 else if(!v)p=label(p,"Auto");else{p=decimal(p,(int)v);p=label(p," fps");}
 if(editing)p=label(p,">");*p=0;
 return settings_text(window,row,0x1e4,0x010c5100,s,(u32)(p-s)+1);
}
static u32 settings_caption(u64 window,u32 row){
 const char *name=row?"Full speed recovery":"Buffer clearing speed";
 u32 len=0;while(name[len])len++;
 return settings_text(window,row,0x70,0x010c0b00,name,len+1);
}
static u32 settings_prepare(u64 window){
 u64 source=settings_item(window,9);if(!source||*(volatile u32 *)source!=23)return 0;
 /* The normal page must still have exactly its two stock rows. Reserved
  * proxy entries are accepted on subsequent refreshes of this same page. */
 volatile u32 *slots=(volatile u32 *)0x265150;
 if((slots[0]!=1&&slots[0]!=0x80000096u)||(slots[2]!=1&&slots[2]!=0x80000097u))return 0;
 u32 failures=settings_ui.failures;
 for(u32 row=0;row<2;row++){
  u32 id=11+row;u64 item=settings_item(window,id);if(!item)return 0;
  if(*(volatile u32 *)item!=23){
   u64 wrapper=CALL(0xe0b85cf0,u64 (*)(void *,u32))((void *)window,id);
   CALL(0xe0b894c0,u32 (*)(void *))((void *)wrapper);
   u64 replacement=CALL(0xe0b896e0,u64 (*)(void *,u32,int,int,int,int,u32))
    ((void *)window,23,0,104+52*(int)row,720,52,id);
   if(replacement<=3||(replacement&1))return 0;
   item=settings_item(window,id);if(!item)return 0;
  }
  CALL(0xe064de10,void (*)(void *,u32,u32))((void *)window,id,0);
  /* Native class clone deep-copies its optional frame table. It preserves the
   * target's parent, item ID, position and size. Native teardown owns it. */
  if(CALL(0xe0bb7c50,u32 (*)(void *,void *))((void *)source,(void *)item))return 0;
  setting_word(window,id,7,0); /* Never inherit the source's focus. */
  setting_word(window,id,8,0); /* Enabled. */
  setting_word(window,id,0x0b0c3700,1); /* No caption scroll timer. */
  setting_word(window,id,0x000c5400,0); /* No value scroll timer. */
  settings_caption(window,row);
  int position[2]={520,0};setting_attr(window,id,0x050c1000,position,8);
  for(u32 icon=0;icon<12;icon++)setting_word(window,id,0x081c5900+icon,0x50000000);
  settings_ui.items[row]=item;settings_value(window,row);
  CALL(0xe0b856a0,u32 (*)(void *,int,int,u32))((void *)window,0,104+52*(int)row,id);
  /* The clone includes source visibility. Keep both additions hidden until
   * both are configured, so a partial failure cannot expose a proxy action. */
  CALL(0xe064de10,void (*)(void *,u32,u32))((void *)window,id,0);
 }
 if(settings_ui.failures!=failures)return 0;
 /* Publish only after both widgets are complete. CtrlSrv serializes this
  * operation with navigation; the next refresh enables the two rows. */
 slots[0]=0x80000096u;slots[1]=11;slots[2]=0x80000097u;slots[3]=12;
 settings_ui.source=source;settings_ui.ready=1;settings_ui.dirty=1;return 1;
}
static void settings_create(void){} /* No overlay windows or startup allocation. */
static void settings_poll(void){
 if(settings_ui.inside)return;settings_ui.inside=1;settings_ui.queued=0;settings_ui.stage=1;
 u64 window=*(volatile u64 *)0x26a530;
 if(window<=3||(window&1)){
  settings_ui.window=0;settings_ui.ready=0;settings_ui.editing=0;settings_ui.pending_focus=0;goto done;
 }
 if(*(volatile u64 *)window!=0xe2cc5b50||*(volatile u32 *)(window+0x174))goto done;
 u64 callback=*(volatile u64 *)(window+0x78);
 if(callback!=0xe08b67a0&&callback!=(u64)buffer_drive_dialog)goto done;
 if(callback==0xe08b67a0){
  settings_ui.window=window;settings_ui.ready=0;settings_ui.editing=0;settings_ui.pending_focus=0;
  u64 replacement=(u64)buffer_drive_dialog;
  __asm__ volatile("stlr %0,[%1]"::"r"(replacement),"r"(window+0x78):"memory");settings_ui.attached++;
 }
 if(!drive_page()){settings_ui.ready=0;settings_ui.editing=0;settings_ui.pending_focus=0;goto done;}
 settings_ui.stage=2;
 volatile u32 *slots=(volatile u32 *)0x265150;
 if(!settings_ui.ready||slots[0]==1||slots[2]==1||settings_item(window,9)!=settings_ui.source||
    settings_item(window,11)!=settings_ui.items[0]||settings_item(window,12)!=settings_ui.items[1]){
  settings_ui.ready=0;if(!settings_prepare(window)){
   settings_ui.failures++;
   /* A failed/recreated native widget must not leave an activatable proxy. */
   for(u32 row=0;row<2;row++){
    if(settings_item(window,11+row))CALL(0xe064de10,void (*)(void *,u32,u32))((void *)window,11+row,0);
    slots[row*2]=1;slots[row*2+1]=0;
   }
   if(extra_row(drive_focus(window)))CALL(0xe0b875b0,u32 (*)(void *,u32))((void *)window,9);
   goto done;
  }
 }
 /* Native property clients run before us and may rewrite a proxy's content.
  * Check the live TextMenu strings; an unchanged property needs no redraw. */
 for(u32 row=0;row<2;row++){
  if(settings_caption(window,row))settings_ui.dirty=1;
  if(settings_value(window,row))settings_ui.dirty=1;
 }
 if(!settings_ui.dirty&&!bar_item_visible(window,11))settings_ui.dirty=1;
 if(!settings_ui.dirty&&!bar_item_visible(window,12))settings_ui.dirty=1;
 if(settings_ui.dirty){
  settings_ui.dirty=0;settings_ui.stage=3;
  /* Native property updates can refresh proxy values. Restore our text only;
   * this never dispatches either stock CFn or writes a Canon setting. */
  for(u32 row=0;row<2;row++){
   settings_caption(window,row);
   settings_value(window,row);
   CALL(0xe0b856a0,u32 (*)(void *,int,int,u32))((void *)window,0,104+52*(int)row,11+row);
   CALL(0xe0837ab0,void (*)(void *,u32,u32))((void *)window,11+row,1);
  }
  u32 focus=settings_ui.pending_focus;settings_ui.pending_focus=0;
  if(focus==11||focus==12)CALL(0xe0b875b0,u32 (*)(void *,u32))((void *)window,focus);
  CALL(0xe0b85e60,u32 (*)(void *))((void *)window);settings_ui.refreshes++;
 }
 done:settings_ui.stage=0;settings_ui.inside=0;
}
static u32 settings_queued_event(u32 event,void *data){
 if(event!=SETTINGS_EVENT||data!=(void *)&settings_ui)return 0;
 settings_poll();return 1;
}
