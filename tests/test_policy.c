#include "../shared/Policy.h"
#include <assert.h>
#include <stdio.h>
static int qualifies(WPPolicy *p,double t,int current,int a,int b){assert(WPPolicyStep(p,t,true,current,a,b)==-1);return WPPolicyStep(p,t+15,true,current,a,b);}
int main(void){WPPolicy p;WPPolicyReset(&p);
 /* Living room 5 GHz becomes weak in bedroom: choose the non-5G SSID. */
 assert(qualifies(&p,0,0,-84,-61)==1);
 /* Walking back to living room: reverse selection works equally; no band/name preference. */
 assert(WPPolicyStep(&p,30,true,1,-54,-81)==-1);
 assert(qualifies(&p,75,1,-54,-81)==0);
 WPPolicyReset(&p);assert(qualifies(&p,0,0,-70,-52)==1);
 assert(WPBetterSignal(-78,-70));assert(WPBetterSignal(-70,-52));
 assert(!WPBetterSignal(-55,-50));assert(!WPBetterSignal(-78,-74));
 assert(!WPBetterSignal(-90,-83));assert(!WPBetterSignal(0,-50));assert(!WPBetterSignal(-90,0));
 WPPolicyReset(&p);assert(WPPolicyStep(&p,0,true,0,-84,-61)==-1);
 for(int i=1;i<15;i++)assert(WPPolicyStep(&p,i,true,0,-84,-61)==-1);
 assert(p.samples==1);assert(WPPolicyStep(&p,15,true,0,-84,-61)==1);
 /* A single transient spike must not trigger; bad/unknown measurements reset confirmation. */
 WPPolicyReset(&p);assert(WPPolicyStep(&p,0,true,0,-84,-61)==-1);
 assert(WPPolicyStep(&p,15,true,0,-60,-61)==-1);assert(p.samples==0);
 assert(WPPolicyStep(&p,30,true,0,-84,-61)==-1);
 assert(WPPolicyStep(&p,45,true,0,-84,0)==-1);assert(p.samples==0);
 assert(WPPolicyStep(&p,60,true,-1,-84,-61)==-1);
 assert(WPPolicyStep(&p,75,false,0,-84,-61)==-1);
 assert(WPPolicyStep(&p,90,true,0,-101,-61)==-1);
 assert(WPPolicyStep(&p,105,true,0,-84,60)==-1);
 /* A scan gap is not evidence that the advantage was continuously observed. */
 WPPolicyReset(&p);assert(WPPolicyStep(&p,0,true,0,-84,-61)==-1);
 assert(WPPolicyStep(&p,60,true,0,-84,-61)==-1);assert(p.samples==1);
 assert(WPPolicyStep(&p,75,true,0,-84,-61)==1);
 WPPolicyReset(&p);for(int i=0;i<12;i++)assert(qualifies(&p,i*90,0,-84,-61)==1);
 assert(WPPolicyStep(&p,1200,true,0,-84,-61)==-1);
 assert(WPPolicyStep(&p,1215,true,0,-84,-61)==-1);
 assert(qualifies(&p,3600,0,-84,-61)==1);
 /* Switching direction during confirmation starts fresh. */
 WPPolicyReset(&p);assert(WPPolicyStep(&p,0,true,0,-84,-61)==-1);
 assert(WPPolicyStep(&p,15,true,1,-54,-81)==-1);assert(p.candidate==0&&p.samples==1);
 puts("PASS: room-to-room 5G/plain SSIDs both directions; weak/clearly-better signal; 15-second confirmation; no flapping; cooldown; hourly cap; missing RSSI and stale scans");return 0;}
