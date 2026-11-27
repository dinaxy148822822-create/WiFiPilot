#ifndef WP_POLICY_H
#define WP_POLICY_H
#include <stdbool.h>
#include <string.h>
/* Signals, not SSID spellings or advertised bands, decide. Monotonic seconds. */
#define WP_SCAN_INTERVAL 5
#define WP_IDLE_SCAN_INTERVAL 15
#define WP_UNKNOWN_SCAN_INTERVAL 10
#define WP_CONFIRM_SECONDS 5
#define WP_COOLDOWN_SECONDS 30
#define WP_MAX_ATTEMPTS_HOUR 12
#define WP_MAX_SAMPLE_GAP 30

typedef struct { int candidate, samples, count; double since, lastSample, lastSwitch, window; } WPPolicy;
static inline void WPPolicyReset(WPPolicy *p) { memset(p,0,sizeof(*p));p->candidate=-1;p->lastSample=-100000;p->lastSwitch=-100000; }
static inline bool WPRSSIValid(int r) { return r>=-100 && r<=-1; }
/* Passive current-network RSSI is read without requesting a new radio scan. */
static inline int WPScanDelay(int currentRSSI,bool confirming) {
    if(confirming)return WP_SCAN_INTERVAL;
    if(!WPRSSIValid(currentRSSI))return WP_UNKNOWN_SCAN_INTERVAL;
    return currentRSSI<=-67?WP_SCAN_INTERVAL:WP_IDLE_SCAN_INTERVAL;
}
static inline bool WPBetterSignal(int current,int other) {
    if(!WPRSSIValid(current)||!WPRSSIValid(other))return false;
    int advantage=other-current;
    /* Leave weak coverage for a usable network, or a mediocre network for a much stronger one. */
    return (current<=-72 && other>=-72 && advantage>=8)
        || (current<=-65 && other>=-67 && advantage>=15);
}
static inline int WPPolicyStep(WPPolicy *p,double now,bool enabled,int current,int r0,int r1) {
    int r[2]={r0,r1};
    if(!enabled||current<0||current>1||!WPBetterSignal(r[current],r[1-current])){p->candidate=-1;p->samples=0;return -1;}
    if(now-p->lastSwitch<WP_COOLDOWN_SECONDS){p->candidate=-1;p->samples=0;return -1;}
    if(now-p->window>=3600){p->window=now;p->count=0;}
    if(p->count>=WP_MAX_ATTEMPTS_HOUR){p->candidate=-1;p->samples=0;return -1;}
    int target=1-current;
    if(p->candidate!=target||now-p->lastSample>WP_MAX_SAMPLE_GAP){p->candidate=target;p->since=now;p->samples=1;p->lastSample=now;return -1;}
    if(now-p->lastSample<WP_CONFIRM_SECONDS)return -1;
    p->lastSample=now;p->samples++;
    if(p->samples<2||now-p->since<WP_CONFIRM_SECONDS)return -1;
    p->lastSwitch=now;p->count++;p->candidate=-1;p->samples=0;return target;
}
#endif
