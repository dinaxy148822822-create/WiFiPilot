#ifndef WP_POLICY_H
#define WP_POLICY_H
#include <stdbool.h>
#include <string.h>
/* Pure decision logic. Does not perform network operations. Time is monotonic seconds. */
typedef struct { int candidate, samples, count; double since, lastSample, lastSwitch, window; } WPPolicy;
static inline void WPPolicyReset(WPPolicy *p) { memset(p,0,sizeof(*p)); p->candidate=-1;p->lastSample=-100000;p->lastSwitch=-100000; }
static inline bool WPRSSIValid(int value) { return value>=-100 && value<=-1; }
static inline int WPPolicyStep(WPPolicy *p,double now,bool enabled,int current,int r0,int r1) {
    int values[2]={r0,r1};
    if (!enabled || current<0 || current>1 || !WPRSSIValid(values[current])) {p->candidate=-1;p->samples=0;return -1;}
    int target=1-current;
    if (!WPRSSIValid(values[target]) || values[current]>-75 || values[target]<-68 || values[target]-values[current]<12) {p->candidate=-1;p->samples=0;return -1;}
    if (now-p->lastSwitch<180) {p->candidate=-1;p->samples=0;return -1;}
    if (now-p->window>=3600) {p->window=now;p->count=0;}
    if (p->count>=4) return -1;
    if (p->candidate!=target) {p->candidate=target;p->since=now;p->samples=1;p->lastSample=now;return -1;}
    if (now-p->lastSample<30) return -1;
    p->lastSample=now;p->samples++;
    if(p->samples<3 || now-p->since<90) return -1;
    p->lastSwitch=now;p->count++;p->candidate=-1;p->samples=0;return target;
}
#endif
