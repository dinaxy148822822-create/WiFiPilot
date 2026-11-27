#include "../shared/Policy.h"
#include <assert.h>
#include <stdio.h>
static int qualifying(WPPolicy *p,double t,int current){int r0=current==0?-83:-60,r1=current==0?-60:-83;assert(WPPolicyStep(p,t,true,current,r0,r1)==-1);assert(WPPolicyStep(p,t+45,true,current,r0,r1)==-1);return WPPolicyStep(p,t+90,true,current,r0,r1);}
int main(void){WPPolicy p;WPPolicyReset(&p);
 assert(qualifying(&p,0,0)==1);
 assert(WPPolicyStep(&p,100,true,1,-60,-83)==-1);
 assert(qualifying(&p,270,1)==0);
 WPPolicyReset(&p);for(int i=0;i<4;i++)assert(qualifying(&p,i*300,0)==1);
 assert(WPPolicyStep(&p,1400,true,0,-83,-60)==-1);
 assert(qualifying(&p,3600,0)==1);
 WPPolicyReset(&p);assert(WPPolicyStep(&p,0,true,0,-83,-60)==-1);
 for(int i=1;i<20;i++)assert(WPPolicyStep(&p,i,true,0,-83,-60)==-1);
 assert(p.samples==1);
 assert(WPPolicyStep(&p,45,true,0,0,-60)==-1);assert(p.samples==0);
 assert(WPPolicyStep(&p,90,true,0,-83,0)==-1);assert(p.samples==0);
 assert(WPPolicyStep(&p,135,true,0,-101,-60)==-1);
 assert(WPPolicyStep(&p,180,true,0,60,80)==-1);
 assert(WPPolicyStep(&p,225,true,0,-70,-45)==-1);
 assert(WPPolicyStep(&p,270,true,0,-80,-69)==-1);
 assert(WPPolicyStep(&p,315,true,0,-76,-66)==-1);
 assert(WPPolicyStep(&p,360,true,-1,-90,-50)==-1);
 assert(WPPolicyStep(&p,405,false,0,-90,-50)==-1);
 assert(qualifying(&p,450,0)==1);
 WPPolicyReset(&p);assert(WPPolicyStep(&p,0,true,0,-83,-60)==-1);
 assert(WPPolicyStep(&p,45,true,1,-60,-83)==-1);assert(p.candidate==0&&p.samples==1);
 puts("PASS: hysteresis, stability, rate limits, cooldown, missing/invalid RSSI, opt-in, external SSID, candidate reset");return 0;}
