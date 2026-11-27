#import <Foundation/Foundation.h>
#import "WPRadio.h"
#import "../shared/IPC.h"
#import "../shared/Policy.h"
#include <sys/stat.h>
#include <signal.h>

static NSString *const WPConfig=@"/var/jb/var/lib/wifipilot/selection.json";
@interface WPPilot : NSObject {
    WPRadio *_radio;
    NSString *_a,*_b,*_lastSSID,*_pending,*_note;
    NSMutableSet *_verified;
    BOOL _enabled;
    double _lastScanStarted;
    WPPolicy _policy;
    NSTimer *_timer;
}
- (NSDictionary *)handle:(NSDictionary *)command;
- (void)tick;
@end
@implementation WPPilot
- (instancetype)init {
    if(!(self=[super init]))return nil;
    _a=@"";_b=@"";_pending=@"";_note=@"ready_auto_off";_verified=[NSMutableSet set];WPPolicyReset(&_policy);
    mkdir("/var/jb/var/lib/wifipilot",0700);
    struct stat directory;
    if(lstat("/var/jb/var/lib/wifipilot",&directory)!=0||!S_ISDIR(directory.st_mode)||directory.st_uid!=0||(directory.st_mode&0022)){return nil;}
    NSData *stored=[NSData dataWithContentsOfFile:WPConfig];
    if(stored.length&&stored.length<=8192){id value=[NSJSONSerialization JSONObjectWithData:stored options:0 error:NULL];if([value isKindOfClass:NSDictionary.class]){
        if([self validName:value[@"a"]]&&[self validName:value[@"b"]]&&![value[@"a"] isEqual:value[@"b"]]){_a=value[@"a"];_b=value[@"b"];}
    }}
    // Session starts OFF, even if the previous daemon session was enabled.
    _radio=[WPRadio new];_lastSSID=_radio.current;
    __weak WPPilot *weakSelf=self;
    _radio.scanFinished=^(int error){[weakSelf scanFinished:error];};
    _radio.joinFinished=^(int error){[weakSelf associationFinished:error];};
    _timer=[NSTimer scheduledTimerWithTimeInterval:2 target:self selector:@selector(tick) userInfo:nil repeats:YES];_timer.tolerance=0.25;
    return self;
}
- (BOOL)validName:(id)value {return [value isKindOfClass:NSString.class]&&[value length]>0&&[value lengthOfBytesUsingEncoding:NSUTF8StringEncoding]<=32;}
- (void)disable:(NSString *)note {_enabled=NO;_note=note;_policy.candidate=-1;_policy.samples=0;}
- (NSDictionary *)snapshot {
    [_radio checkTimeout];
    return @{@"version":@"0.3.0",@"available":@(_radio.available),@"busy":@(_radio.busy||_pending.length>0),@"wifiOn":@(_radio.powered),@"hotspot":@(_radio.hotspot),@"enabled":@(_enabled),@"a":_a,@"b":_b,@"current":_radio.current,@"known":_radio.known,@"signals":_radio.signals,@"testedA":@([_verified containsObject:_a]),@"testedB":@([_verified containsObject:_b]),@"note":_note?:@"",@"radio":_radio.message};
}
- (NSDictionary *)reply:(NSString *)error {NSMutableDictionary *result=[[self snapshot] mutableCopy];if(error)result[@"error"]=error;return result;}
- (NSDictionary *)handle:(NSDictionary *)command {
    id action=command[@"action"];if(![action isKindOfClass:NSString.class])return [self reply:@"invalid_command"];
    if([action isEqual:@"status"])return [self reply:nil];
    if([action isEqual:@"pause"]){[self disable:@"paused_by_user"];return [self reply:nil];}
    if(!_radio.available)return [self reply:@"radio_unavailable"];
    if([action isEqual:@"configure"]){
        if(_radio.busy||_pending.length)return [self reply:@"operation_in_progress"];
        NSString *a=command[@"a"],*b=command[@"b"];NSArray *known=_radio.known;
        if(![self validName:a]||![self validName:b]||[a isEqual:b]||![known containsObject:a]||![known containsObject:b])return [self reply:@"choose_two_saved_networks"];
        [self disable:@"pair_saved_test_both"];_a=[a copy];_b=[b copy];[_verified removeAllObjects];
        NSData *data=[NSJSONSerialization dataWithJSONObject:@{@"a":_a,@"b":_b} options:0 error:NULL];
        if(![data writeToFile:WPConfig options:NSDataWritingAtomic error:NULL])return [self reply:@"configuration_write_failed"];
        chmod(WPConfig.fileSystemRepresentation,0600);return [self reply:nil];
    }
    if([action isEqual:@"scan"]){
        if(_pending.length)return [self reply:@"operation_in_progress"];
        return [self reply:[_radio scan]?nil:_radio.message];
    }
    if([action isEqual:@"join"]){
        if(![command[@"slot"] isKindOfClass:NSNumber.class])return [self reply:@"invalid_slot"];
        NSInteger slot=[command[@"slot"] integerValue];if(slot<0||slot>1)return [self reply:@"invalid_slot"];
        [self disable:@"manual_connection"];NSString *target=slot==0?_a:_b;
        return [self reply:[self join:target manual:YES]?nil:@"join_not_started"];
    }
    if([action isEqual:@"enable"]){
        NSArray *known=_radio.known;NSString *current=_radio.current;
        if(!_a.length||!_b.length||![known containsObject:_a]||![known containsObject:_b])return [self reply:@"choose_two_saved_networks"];
        if(![_verified containsObject:_a]||![_verified containsObject:_b])return [self reply:@"test_both_networks_first"];
        if(_radio.busy||_pending.length)return [self reply:@"operation_in_progress"];
        if(!_radio.powered||_radio.hotspot)return [self reply:@"wifi_off_or_hotspot"];
        if(![current isEqual:_a]&&![current isEqual:_b])return [self reply:@"current_network_not_in_pair"];
        if(NSProcessInfo.processInfo.lowPowerModeEnabled)return [self reply:@"low_power_mode"];
        _policy.candidate=-1;_policy.samples=0;_enabled=YES;_note=@"automatic_monitoring";_lastSSID=current;_lastScanStarted=-100000;
        return [self reply:nil];
    }
    return [self reply:@"unknown_command"];
}
- (BOOL)join:(NSString *)target manual:(BOOL)manual {
    if(!_radio.available||_radio.busy||_pending.length||!target.length||![_radio.known containsObject:target])return NO;
    if([_radio.current isEqual:target]){if(manual)[_verified addObject:target];_note=@"already_connected_verified";return YES;}
    _pending=[target copy];_note=manual?@"manual_join_pending":@"automatic_join_pending";
    if(![_radio join:target]){_pending=@"";[self disable:@"join_not_started"];return NO;}
    return YES;
}
- (void)associationFinished:(int)error {
    NSString *target=[_pending copy];
    if(error){_pending=@"";[self disable:@"association_failed_auto_off"];return;}
    if(!target.length)return;
    [self confirmAssociation:target retry:0];
}
- (void)confirmAssociation:(NSString *)target retry:(int)retry {
    if(![_pending isEqual:target])return;
    NSString *current=_radio.current;
    if([current isEqual:target]){_pending=@"";[_verified addObject:target];_lastSSID=current;_note=@"association_verified";return;}
    if(retry>=4){_pending=@"";[self disable:@"association_not_confirmed_auto_off"];return;}
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,NSEC_PER_SEC/2),dispatch_get_main_queue(),^{[self confirmAssociation:target retry:retry+1];});
}
- (BOOL)observeExternalSSID:(NSString *)current {
    if(_pending.length||[_lastSSID isEqual:current])return NO;
    _lastSSID=current;_policy.candidate=-1;_policy.samples=0;
    if(current.length&&([current isEqual:_a]||[current isEqual:_b])){
        // iOS may hand over first. Adopt the selected network, don't disable room-to-room monitoring.
        _policy.lastSwitch=NSProcessInfo.processInfo.systemUptime;
        _lastScanStarted=_policy.lastSwitch;_note=@"pair_change_cooldown";
    }else [self disable:@"external_network_change_auto_off"];
    return YES;
}
- (void)scanFinished:(int)error {
    if(error){[self disable:@"scan_failed_auto_off"];return;}
    if(!_enabled)return;
    NSString *current=_radio.current;
    if([self observeExternalSSID:current])return;
    NSArray *known=_radio.known;
    if(![known containsObject:_a]||![known containsObject:_b]){[self disable:@"saved_network_removed_auto_off"];return;}
    if(NSProcessInfo.processInfo.lowPowerModeEnabled||!_radio.powered||_radio.hotspot){[self disable:@"power_or_hotspot_auto_off"];return;}
    int index=[current isEqual:_a]?0:([current isEqual:_b]?1:-1);
    int choice=WPPolicyStep(&_policy,NSProcessInfo.processInfo.systemUptime,YES,index,[_radio.signals[_a] intValue],[_radio.signals[_b] intValue]);
    double now=NSProcessInfo.processInfo.systemUptime;
    if(choice>=0){if(![self join:choice==0?_a:_b manual:NO])[self disable:@"join_not_started"];}
    else if(_policy.candidate>=0)_note=@"better_signal_confirming";
    else if(now-_policy.lastSwitch<WP_COOLDOWN_SECONDS)_note=@"handover_cooldown";
    else if(_policy.count>=WP_MAX_ATTEMPTS_HOUR)_note=@"handover_hour_limit";
    else _note=@"monitoring_best_signal";
}
- (void)tick {
    [_radio checkTimeout];if(!_enabled)return;
    if(!_radio.available){[self disable:@"radio_unavailable_auto_off"];return;}
    NSString *current=_radio.current;
    if([self observeExternalSSID:current])return;
    if(!_radio.powered||_radio.hotspot||NSProcessInfo.processInfo.lowPowerModeEnabled){[self disable:@"power_or_hotspot_auto_off"];return;}
    double now=NSProcessInfo.processInfo.systemUptime;
    if(!_radio.busy&&!_pending.length){
        int delay=WPScanDelay([_radio currentRSSI],_policy.candidate>=0);
        if(now-_lastScanStarted>=delay&&[_radio scan])_lastScanStarted=now;
    }
}
@end

int main(void){@autoreleasepool {
    signal(SIGPIPE,SIG_IGN);
    WPPilot *pilot=[WPPilot new];if(!pilot)return 2;
    int listener=socket(AF_UNIX,SOCK_STREAM,0);if(listener<0)return 3;
    struct sockaddr_un addr;memset(&addr,0,sizeof(addr));addr.sun_family=AF_UNIX;strlcpy(addr.sun_path,WP_SOCKET,sizeof(addr.sun_path));
    unlink(WP_SOCKET);mode_t previous=umask(0077);
    int error=bind(listener,(struct sockaddr *)&addr,sizeof(addr));umask(previous);
    if(error||chown(WP_SOCKET,501,501)||chmod(WP_SOCKET,0600)||listen(listener,4)){close(listener);unlink(WP_SOCKET);return 4;}
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY,0),^{
        for(;;){@autoreleasepool {
            int peer=accept(listener,NULL,NULL);if(peer<0){if(errno==EINTR)continue;break;}
            uid_t uid=(uid_t)-1;gid_t gid=(gid_t)-1;
            if(getpeereid(peer,&uid,&gid)!=0||(uid!=501&&uid!=0)){close(peer);continue;}
            WPTimeouts(peer);NSDictionary *request=WPRead(peer);__block NSDictionary *reply=nil;
            if(request)dispatch_sync(dispatch_get_main_queue(),^{reply=[pilot handle:request];});
            if(reply)WPWrite(peer,reply);close(peer);
        }}
    });
    [[NSRunLoop currentRunLoop] run];close(listener);unlink(WP_SOCKET);
}return 0;}
