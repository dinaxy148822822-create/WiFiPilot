#import <Foundation/Foundation.h>
@interface WPRadio : NSObject
@property(nonatomic,copy) void (^scanFinished)(int error);
@property(nonatomic,copy) void (^joinFinished)(int error);
@property(nonatomic,readonly) BOOL available;
@property(nonatomic,readonly) BOOL busy;
@property(nonatomic,readonly) NSString *message;
@property(nonatomic,readonly) NSDictionary<NSString *,NSNumber *> *signals;
- (NSArray<NSString *> *)known;
- (NSString *)current;
- (int)currentRSSI;
- (BOOL)powered;
- (BOOL)hotspot;
- (BOOL)scan;
- (BOOL)join:(NSString *)ssid;
- (void)checkTimeout;
@end
