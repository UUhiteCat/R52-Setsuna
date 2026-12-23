/* B005 measured 77..85 weighted jobs at pressure, then 17 at held-burst
 * equilibrium while raw CapMem remained6. Raw-pool fullness cannot release
 * this throttle. Native gates still own allocation, release, and timer safety.
 * Queue units are weighted work, not frames. Defaults target that observed
 * configuration. Keep this reference fixed during a held burst: a transient
 * raw-pool pressure edge is not a new measurement of queue capacity. */
volatile u32 recovery_percent=50;
volatile u32 drain_fps=0; /*0: established Auto; otherwise requested FPS ceiling.*/
static volatile struct {
 u32 pressure,active,previous_condition,window_jobs,window_calls;
 u32 entries,recoveries,pressure_updates,last_jobs,entry_jobs,resume_jobs;
 u32 learned_half_periods,raw_emergencies,applied_fps;
} queue_control={.pressure=80};
u32 queue_pressure(void){
 u32 p=queue_control.pressure;return p>=16&&p<=149?p:80;
}
u32 queue_resume(void){
 u32 pct=recovery_percent;
 if(pct<40||pct>90||pct%10)pct=50;
 return queue_pressure()*(100-pct)/100;
}
u32 valid_drain_fps(void){
 u32 f=drain_fps;
 return (f>=1&&f<=6)||f==8||f==10||f==12||f==15?f:0;
}
static u64 drain_delay(u64 base,u32 fps){
 if(!fps)return 0;
 /* Use the retained 30fps trace's ~33333-tick cadence as the timebase.
  * Target FPS remains approximate; native deadlines can always be later. */
 u64 period=(1000000ull+fps-1)/fps;
 return period>base?period-base:0;
}
void pacing_update(u32 memory,u64 now,u32 jobs,u32 condition){
 u64 dt=pacing.last?now-pacing.last:0;
 if(pacing.last&&now<pacing.last){
  pacing.last=0;pacing.base=0;pacing.delay=0;dt=0;
  queue_control.active=0;queue_control.window_calls=0;
 }
 pacing.calls++;pacing.memory=memory;
 if(dt&&!pacing.delay&&memory>=14&&memory<=22&&(!pacing.base||dt<pacing.base))pacing.base=dt;
 pacing.last=now;pacing.previous_memory=memory;queue_control.last_jobs=jobs;
 u32 pressure=queue_pressure();
 u32 edge=(condition&15)&~queue_control.previous_condition;
 queue_control.previous_condition=condition;
 u32 entry=pressure*4/5;
 u32 resume=queue_resume();
 queue_control.entry_jobs=entry;queue_control.resume_jobs=resume;
 /* Keep pressure hysteresis across a brief shutter release/repress. Free raw
  * slots after a release cannot cause a full-rate restart with a high queue. */
 if(queue_control.active&&jobs<=resume&&!(condition&15)&&memory>4&&memory<=22){
  /* Reuse the cadence that actually drained this queue on the next cycle.
   * Half-period units track a later change in learned fast cadence. */
  if(pacing.base&&pacing.delay){
   u64 half=(2*pacing.delay+pacing.base-1)/pacing.base;
   queue_control.learned_half_periods=half>16?16:(u32)half;
  }
  queue_control.active=0;queue_control.recoveries++;
  queue_control.window_calls=0;pacing.delay=0;return;
 }
 u64 base=pacing.base;if(!base||base>=0x10000000ull)return;
 u32 fps=valid_drain_fps();u64 floor=drain_delay(base,fps);
 if(queue_control.applied_fps!=fps){
  queue_control.applied_fps=fps;queue_control.learned_half_periods=0;
  if(queue_control.active)pacing.delay=fps?floor:2*base;
  queue_control.window_jobs=jobs;queue_control.window_calls=0;
 }
 if(!queue_control.active){
  if(jobs<entry&&!(condition&15)&&memory>4)return;
  queue_control.active=1;queue_control.entries++;
  queue_control.window_jobs=jobs;queue_control.window_calls=0;
  u32 half=queue_control.learned_half_periods;
  if(half<4)half=4;if(half>16)half=16;
  pacing.delay=fps?floor:(base*half+1)/2;
  if(memory<=4){queue_control.raw_emergencies++;if(pacing.delay<4*base)pacing.delay=4*base;}
  return;
 }
 /* Start with more headroom and the last draining cadence. Adapt in two-release windows
  * until work is draining; a flat queue also gets a small extra interval so
  * it can eventually reach the recovery threshold. Avoid per-frame jitter.
  * Native pressure/upper boundary takes the immediate stronger increment. */
 u64 step=0;
 if(edge||jobs>=pressure||memory<=4){
  step=base;queue_control.window_jobs=jobs;queue_control.window_calls=0;
  if(memory<=4)queue_control.raw_emergencies++;
 }else if(++queue_control.window_calls>=2){
  if(jobs>=queue_control.window_jobs)step=(jobs-queue_control.window_jobs>=2)?base:(base+1)/2;
  queue_control.window_jobs=jobs;queue_control.window_calls=0;
 }
 if(pacing.delay<floor)pacing.delay=floor;
 if(step){u64 cap=8*base;if(cap<floor)cap=floor;
  u64 next=pacing.delay+step;pacing.delay=next>cap?cap:next;
 }
}
