#include "../shared/Policy.h"
#include <assert.h>
#include <stdio.h>
static int qualifies(WPPolicy *p,double t,int current,int a,int b){assert(WPPolicyStep(p,t,true,current,a,b)==-1);return WPPolicyStep(p,t+5,true,current,a,b);}
int main(void){WPPolicy p;WPPolicyReset(&p);
 assert(WPScanDelay(-55,false)==15);assert(WPScanDelay(-74,false)==5);assert(WPScanDelay(-55,true)==5);assert(WPScanDelay(0,false)==10);assert(WPScanDelay(12,false)==10);assert(WPScanDelay(0,true)==5);
 assert(qualifies(&p,0,0,-73,-62)==1);
 assert(WPPolicyStep(&p,10,true,1,-54,-81)==-1);
 assert(qualifies(&p,35,1,-54,-81)==0);
 WPPolicyReset(&p);assert(qualifies(&p,0,0,-70,-52)==1);
 assert(WPBetterSignal(-72,-64));assert(!WPBetterSignal(-71,-63));assert(!WPBetterSignal(-55,-50));assert(!WPBetterSignal(-78,-74));assert(!WPBetterSignal(-90,-83));
 WPPolicyReset(&p);assert(WPPolicyStep(&p,0,true,0,-84,-61)==-1);
 for(int i=1;i<5;i++)assert(WPPolicyStep(&p,i,true,0,-84,-61)==-1);
 assert(p.samples==1);assert(WPPolicyStep(&p,5,true,0,-84,-61)==1);
 WPPolicyReset(&p);assert(WPPolicyStep(&p,0,true,0,-84,-61)==-1);
 assert(WPPolicyStep(&p,5,true,0,-60,-61)==-1);assert(p.samples==0);
 assert(WPPolicyStep(&p,10,true,0,-84,-61)==-1);assert(WPPolicyStep(&p,15,true,0,-84,0)==-1);assert(p.samples==0);
 assert(WPPolicyStep(&p,20,true,-1,-84,-61)==-1);assert(WPPolicyStep(&p,25,false,0,-84,-61)==-1);assert(WPPolicyStep(&p,30,true,0,-101,-61)==-1);assert(WPPolicyStep(&p,35,true,0,-84,60)==-1);
 WPPolicyReset(&p);assert(WPPolicyStep(&p,0,true,0,-84,-61)==-1);assert(WPPolicyStep(&p,35,true,0,-84,-61)==-1);assert(p.samples==1);assert(WPPolicyStep(&p,40,true,0,-84,-61)==1);
 WPPolicyReset(&p);for(int i=0;i<12;i++)assert(qualifies(&p,i*45,0,-84,-61)==1);
 assert(WPPolicyStep(&p,600,true,0,-84,-61)==-1);assert(WPPolicyStep(&p,605,true,0,-84,-61)==-1);assert(qualifies(&p,3600,0,-84,-61)==1);
 WPPolicyReset(&p);assert(WPPolicyStep(&p,0,true,0,-84,-61)==-1);assert(WPPolicyStep(&p,5,true,1,-54,-81)==-1);assert(p.candidate==0&&p.samples==1);
 puts("PASS: adaptive scan scheduling; earlier room-to-room decisions both directions; 5 s confirmation; 30 s cooldown; 12/hour cap; no flapping; invalid/stale RSSI fails closed");return 0;}
