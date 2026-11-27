#import "WPRadio.h"
#import "../shared/Policy.h"
#include <dlfcn.h>
#include <CoreFoundation/CoreFoundation.h>

typedef const void *WPRef;
typedef void (*WPScanCB)(WPRef,CFArrayRef,int,const void *);
typedef void (*WPJoinCB)(WPRef,WPRef,CFDictionaryRef,int,const void *);
static struct {
    WPRef (*create)(CFAllocatorRef,int);
    CFArrayRef (*devices)(WPRef),(*networks)(WPRef);
    void (*schedule)(WPRef,CFRunLoopRef,CFStringRef);
    WPRef (*current)(WPRef);
    CFStringRef (*ssid)(WPRef);
    CFPropertyListRef (*property)(WPRef,CFStringRef);
    int (*power)(WPRef),(*mis)(WPRef);
    int (*scan)(WPRef,CFDictionaryRef,WPScanCB,const void *);
    int (*join)(WPRef,WPRef,WPJoinCB,CFDictionaryRef);
} F;
static WPRadio *ActiveRadio;
static void WPScanComplete(WPRef device,CFArrayRef results,int error,const void *context);
static void WPJoinComplete(WPRef device,WPRef network,CFDictionaryRef info,int error,const void *context);

@interface WPRadio () {
    WPRef _manager,_device,_pendingNetwork;
    BOOL _ready,_failed,_scanning,_joining;
    double _deadline,_lastScan;
    NSString *_message;
    NSDictionary *_signals;
}
- (void)receiveScan:(CFArrayRef)results error:(int)error;
- (void)receiveJoin:(int)error;
@end

@implementation WPRadio
- (instancetype)init {
    if(!(self=[super init]))return nil;
    _message=@"not_initialized";_signals=@{};_lastScan=-1000;ActiveRadio=self;
    void *handle=dlopen("/System/Library/PrivateFrameworks/MobileWiFi.framework/MobileWiFi",RTLD_NOW|RTLD_LOCAL);
    if(!handle){_message=@"framework_unavailable";return self;}
#define WP_LOAD(member,symbol) F.member=(__typeof__(F.member))dlsym(handle,symbol)
    WP_LOAD(create,"WiFiManagerClientCreate");WP_LOAD(devices,"WiFiManagerClientCopyDevices");
    WP_LOAD(networks,"WiFiManagerClientCopyNetworks");WP_LOAD(schedule,"WiFiManagerClientScheduleWithRunLoop");
    WP_LOAD(current,"WiFiDeviceClientCopyCurrentNetwork");WP_LOAD(ssid,"WiFiNetworkGetSSID");
    WP_LOAD(property,"WiFiNetworkGetProperty");WP_LOAD(power,"WiFiDeviceClientGetPower");
    WP_LOAD(scan,"WiFiDeviceClientScanAsync");WP_LOAD(join,"WiFiDeviceClientAssociateAsync");WP_LOAD(mis,"WiFiManagerClientGetMISState");
#undef WP_LOAD
    if(!F.create||!F.devices||!F.networks||!F.schedule||!F.current||!F.ssid||!F.property||!F.power||!F.scan||!F.join){_message=@"symbols_unavailable";return self;}
    _manager=F.create(kCFAllocatorDefault,0);
    if(!_manager){_message=@"manager_unavailable";return self;}
    CFArrayRef devices=F.devices(_manager);
    if(devices&&CFGetTypeID(devices)==CFArrayGetTypeID()&&CFArrayGetCount(devices)>0){_device=CFRetain(CFArrayGetValueAtIndex(devices,0));}
    if(devices)CFRelease(devices);
    if(!_device){_message=@"device_or_entitlement_unavailable";return self;}
    F.schedule(_manager,CFRunLoopGetMain(),kCFRunLoopDefaultMode);
    _ready=YES;_message=@"ready_auto_off";
    return self;
}
- (BOOL)available {return _ready&&!_failed;}
- (BOOL)busy {return _scanning||_joining;}
- (NSString *)message {return _message?:@"unknown";}
- (NSDictionary *)signals {return _signals?:@{};}
- (NSString *)name:(WPRef)network {
    if(!network)return @"";
    CFStringRef name=F.ssid(network);
    if(!name||CFGetTypeID(name)!=CFStringGetTypeID())return @"";
    NSString *value=(__bridge NSString *)name;
    return [value lengthOfBytesUsingEncoding:NSUTF8StringEncoding]<=32?[value copy]:@"";
}
- (NSArray *)known {
    if(!self.available)return @[];
    CFArrayRef networks=F.networks(_manager);NSMutableSet *names=[NSMutableSet set];
    if(networks&&CFGetTypeID(networks)==CFArrayGetTypeID()){
        for(CFIndex i=0;i<CFArrayGetCount(networks)&&i<256;i++){
            NSString *name=[self name:CFArrayGetValueAtIndex(networks,i)];if(name.length)[names addObject:name];
        }
    }
    if(networks)CFRelease(networks);
    return [[names allObjects] sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
}
- (NSString *)current {
    if(!self.available)return @"";
    WPRef network=F.current(_device);NSString *name=[self name:network];if(network)CFRelease(network);return name;
}
- (int)currentRSSI {
    if(!self.available)return 0;
    WPRef network=F.current(_device);if(!network)return 0;
    CFPropertyListRef value=F.property(network,CFSTR("RSSI"));int rssi=0;
    if(!value||CFGetTypeID(value)!=CFNumberGetTypeID()||!CFNumberGetValue((CFNumberRef)value,kCFNumberIntType,&rssi)||!WPRSSIValid(rssi))rssi=0;
    CFRelease(network);return rssi;
}
- (BOOL)powered {return self.available&&F.power(_device)==1;}
- (BOOL)hotspot {return self.available&&F.mis&&F.mis(_manager)>0;}
- (BOOL)scan {
    if(!self.available||self.busy||!self.powered||self.hotspot)return NO;
    double now=NSProcessInfo.processInfo.systemUptime;
    if(now-_lastScan<WP_SCAN_INTERVAL){_message=@"scan_rate_limited";return NO;}
    _lastScan=now;_scanning=YES;_deadline=now+20;_message=@"scanning";
    int error=F.scan(_device,(__bridge CFDictionaryRef)@{},WPScanComplete,NULL);
    if(error){_scanning=NO;_message=[NSString stringWithFormat:@"scan_rejected_%d",error];if(self.scanFinished)self.scanFinished(error);return NO;}
    return YES;
}
- (BOOL)join:(NSString *)name {
    if(!self.available||self.busy||!self.powered||self.hotspot||!name.length)return NO;
    CFArrayRef networks=F.networks(_manager);WPRef target=NULL;
    if(networks&&CFGetTypeID(networks)==CFArrayGetTypeID())for(CFIndex i=0;i<CFArrayGetCount(networks)&&i<256;i++){
        WPRef item=CFArrayGetValueAtIndex(networks,i);if([[self name:item] isEqualToString:name]){target=CFRetain(item);break;}
    }
    if(networks)CFRelease(networks);
    if(!target){_message=@"saved_network_unavailable";return NO;}
    _pendingNetwork=target;_joining=YES;_deadline=NSProcessInfo.processInfo.systemUptime+30;_message=@"joining";
    // Do not extract a password, alter saved profiles, power-cycle Wi-Fi or pre-disconnect.
    int error=F.join(_device,target,WPJoinComplete,NULL);
    if(error){[self receiveJoin:error];return NO;}
    return YES;
}
- (void)receiveScan:(CFArrayRef)results error:(int)error {
    if(_failed||!_scanning)return;
    _scanning=NO;NSMutableDictionary *signals=[NSMutableDictionary dictionary];
    if(!error&&results&&CFGetTypeID(results)==CFArrayGetTypeID()){
        NSSet *known=[NSSet setWithArray:self.known];
        for(CFIndex i=0;i<CFArrayGetCount(results)&&i<512;i++){
            WPRef network=CFArrayGetValueAtIndex(results,i);NSString *name=[self name:network];if(![known containsObject:name])continue;
            CFPropertyListRef value=F.property(network,CFSTR("RSSI"));int strength=0;
            if(value&&CFGetTypeID(value)==CFNumberGetTypeID()&&CFNumberGetValue((CFNumberRef)value,kCFNumberIntType,&strength)&&strength>=-100&&strength<=-1){
                if(!signals[name]||[signals[name] intValue]<strength)signals[name]=@(strength);
            }
        }
    }
    _signals=error?@{}:[signals copy];_message=error?[NSString stringWithFormat:@"scan_failed_%d",error]:@"scan_complete";
    if(self.scanFinished)self.scanFinished(error);
}
- (void)receiveJoin:(int)error {
    if(_failed||!_joining)return;
    _joining=NO;if(_pendingNetwork){CFRelease(_pendingNetwork);_pendingNetwork=NULL;}
    _message=error?[NSString stringWithFormat:@"association_failed_%d",error]:@"checking_association";
    if(self.joinFinished)self.joinFinished(error);
}
- (void)checkTimeout {
    if(self.busy&&NSProcessInfo.processInfo.systemUptime>_deadline){
        BOOL wasScan=_scanning;_failed=YES;_scanning=NO;_joining=NO;_message=@"timeout_reinstall_service";
        // Do not recycle this client while an undocumented callback may still arrive.
        if(wasScan&&self.scanFinished)self.scanFinished(-1001);
        if(!wasScan&&self.joinFinished)self.joinFinished(-1001);
    }
}
@end

static void WPScanComplete(WPRef device,CFArrayRef results,int error,const void *context){
    (void)device;(void)context;NSArray *retained=results?CFBridgingRelease(CFRetain(results)):nil;
    dispatch_async(dispatch_get_main_queue(),^{[ActiveRadio receiveScan:(__bridge CFArrayRef)retained error:error];});
}
static void WPJoinComplete(WPRef device,WPRef network,CFDictionaryRef info,int error,const void *context){
    (void)device;(void)network;(void)info;(void)context;
    dispatch_async(dispatch_get_main_queue(),^{[ActiveRadio receiveJoin:error];});
}
