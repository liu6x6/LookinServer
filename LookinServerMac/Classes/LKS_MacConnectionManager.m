#import "LKS_MacConnectionManager.h"
#import "Lookin_PTChannel.h"
#import "LookinDefines.h"
#import "LookinConnectionAttachment.h"
#import "LookinConnectionResponseAttachment.h"
#import "LookinAppInfo.h"
#import "LKS_MacHierarchyMaker.h"
#import "LKS_MacAttributeMaker.h"
#import "LKS_MacAdapter.h"
#import "NSView+LookinServerMac.h"
#import <AppKit/AppKit.h>
#import "LookinStaticAsyncUpdateTask.h"
#import "LookinDisplayItemDetail.h"
#import "LookinAttributeModification.h"
#import "Image+Lookin.h"
#import "LookinObject.h"
#import "NSObject+LookinServerMac.h"
#import "CALayer+LookinServerMac.h"
#import "LookinHierarchyInfo.h"

static const NSUInteger LookinMacHierarchyDetailsTasksPerResponse = 10;

@interface LKS_MacConnectionManager () <Lookin_PTChannelDelegate>
@property (nonatomic, strong) Lookin_PTChannel *peerChannel;
@property (atomic, assign) NSUInteger hierarchyDetailsRequestGeneration;
@end

@implementation LKS_MacConnectionManager

+ (instancetype)sharedInstance {
    static LKS_MacConnectionManager *sharedInstance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[LKS_MacConnectionManager alloc] init];
    });
    return sharedInstance;
}

- (instancetype)init {
    if (self = [super init]) {
        [self searchPortToListenIfNoConnection];
    }
    return self;
}

- (void)searchPortToListenIfNoConnection {
    if (self.peerChannel.isConnected) {
        return;
    }
    NSLog(@"LookinServerMac - Searching port to listen...");
    [self.peerChannel close];
    self.peerChannel = nil;
    
    [self _tryToListenOnPortFrom:LookinSimulatorIPv4PortNumberStart to:LookinSimulatorIPv4PortNumberEnd current:LookinSimulatorIPv4PortNumberStart];
}

- (void)_tryToListenOnPortFrom:(int)fromPort to:(int)toPort current:(int)currentPort {
    Lookin_PTChannel *channel = [Lookin_PTChannel channelWithDelegate:self];
    [channel listenOnPort:currentPort IPv4Address:INADDR_LOOPBACK callback:^(NSError *error) {
        if (error) {
            if (currentPort < toPort) {
                [self _tryToListenOnPortFrom:fromPort to:toPort current:(currentPort + 1)];
            } else {
                NSLog(@"LookinServerMac - Connect failed in the end. Error: %@", error);
            }
        } else {
            NSLog(@"LookinServerMac - Connected successfully on 127.0.0.1:%d", currentPort);
            self.peerChannel = channel;
        }
    }];
}

- (void)_sendData:(NSObject *)data frameOfType:(uint32_t)frameOfType tag:(uint32_t)tag {
    if (self.peerChannel) {
        NSData *archivedData = [NSKeyedArchiver archivedDataWithRootObject:data];
        NSLog(@"LookinServerMac - send type=%u size=%@ bytes", frameOfType, @(archivedData.length));

        dispatch_data_t payload = [archivedData createReferencingDispatchData];
        [self.peerChannel sendFrameOfType:frameOfType tag:tag withPayload:payload callback:nil];
    }
}

#pragma mark - Lookin_PTChannelDelegate

- (BOOL)ioFrameChannel:(Lookin_PTChannel*)channel shouldAcceptFrameOfType:(uint32_t)type tag:(uint32_t)tag payloadSize:(uint32_t)payloadSize {
    if (channel != self.peerChannel) {
        return NO;
    }
    if (type == LookinRequestTypePing || type == LookinRequestTypeApp || type == LookinRequestTypeHierarchy || type == LookinRequestTypeHierarchyDetails || type == LookinRequestTypeInbuiltAttrModification || type == LookinPush_CanceHierarchyDetails) {
        return YES;
    }
    return NO;
}

- (void)ioFrameChannel:(Lookin_PTChannel*)channel didReceiveFrameOfType:(uint32_t)type tag:(uint32_t)tag payload:(Lookin_PTData*)payload {
    id object = nil;
    if (payload) {
        id unarchivedObject = [NSKeyedUnarchiver unarchiveObjectWithData:[NSData dataWithContentsOfDispatchData:payload.dispatchData]];
        if ([unarchivedObject isKindOfClass:[LookinConnectionAttachment class]]) {
            LookinConnectionAttachment *attachment = (LookinConnectionAttachment *)unarchivedObject;
            object = attachment.data;
        } else {
            object = unarchivedObject;
        }
    }
    
    if (type == LookinPush_CanceHierarchyDetails) {
        self.hierarchyDetailsRequestGeneration += 1;
    } else if (type == LookinRequestTypePing) {
        LookinConnectionResponseAttachment *res = [LookinConnectionResponseAttachment new];
        [self _sendData:res frameOfType:type tag:tag];
        
    } else if (type == LookinRequestTypeApp) {
        LookinAppInfo *info = [LookinAppInfo new];
        info.serverReadableVersion = LOOKIN_SERVER_READABLE_VERSION;
        info.swiftEnabledInLookinServer = -1;
        info.appName = [NSRunningApplication currentApplication].localizedName;
        if (!info.appName) {
            info.appName = @"Mac App";
        }
        info.appBundleIdentifier = [[NSBundle mainBundle] bundleIdentifier];
        info.deviceDescription = @"Mac";
        info.osDescription = @"macOS";
        info.deviceType = LookinAppInfoDeviceSimulator;
        info.osMainVersion = 10;
        info.screenWidth = [NSScreen mainScreen].frame.size.width;
        info.screenHeight = [NSScreen mainScreen].frame.size.height;
        info.screenScale = [NSScreen mainScreen].backingScaleFactor;
        info.appInfoIdentifier = [[NSDate date] timeIntervalSince1970];
        
        LookinConnectionResponseAttachment *res = [LookinConnectionResponseAttachment new];
        res.data = info;
        [self _sendData:res frameOfType:type tag:tag];
        NSLog(@"send LookinAppInfo = %@",info);
        
    } else if (type == LookinRequestTypeHierarchy) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSString *clientVersion = nil;
            if ([object isKindOfClass:[NSDictionary class]]) {
                NSDictionary<NSString *, id> *params = object;
                NSString *version = params[@"clientVersion"];
                if ([version isKindOfClass:[NSString class]]) {
                    clientVersion = version;
                }
            }
            
            LookinConnectionResponseAttachment *res = [LookinConnectionResponseAttachment new];
//            res.data = [LKS_MacHierarchyMaker makeHierarchyItems];
            res.data = [LookinHierarchyInfo staticInfoWithLookinVersion:clientVersion];
            [self _sendData:res frameOfType:type tag:tag];
            
            NSLog(@"send LookinRequestTypeHierarchy ");
        });
    } else if (type == LookinRequestTypeHierarchyDetails) {
        NSUInteger requestGeneration = ++self.hierarchyDetailsRequestGeneration;
        NSArray<LookinStaticAsyncUpdateTasksPackage *> *packages = object;
        NSUInteger responsesDataTotalCount = 0;
        for (LookinStaticAsyncUpdateTasksPackage *package in packages) {
            responsesDataTotalCount += package.tasks.count;
        }
        
        dispatch_async(dispatch_get_main_queue(), ^{
            NSMutableArray<LookinDisplayItemDetail *> *details = [NSMutableArray array];
            for (LookinStaticAsyncUpdateTasksPackage *package in packages) {
                NSArray<LookinStaticAsyncUpdateTask *> *packageTasks = package.tasks;
                for (NSUInteger start = 0; start < packageTasks.count; start += LookinMacHierarchyDetailsTasksPerResponse) {
                    if (requestGeneration != self.hierarchyDetailsRequestGeneration) {
                        return;
                    }
                    NSUInteger count = MIN(LookinMacHierarchyDetailsTasksPerResponse, packageTasks.count - start);
                    NSArray<LookinStaticAsyncUpdateTask *> *taskBatch = [packageTasks subarrayWithRange:NSMakeRange(start, count)];
                    for (LookinStaticAsyncUpdateTask *task in taskBatch) {
                    LookinDisplayItemDetail *detail = [LookinDisplayItemDetail new];
                    detail.displayItemOid = task.oid;
                    
                    NSObject *targetObj = [NSObject lks_objectWithOid:task.oid];
                    if ([targetObj isKindOfClass:[NSView class]]) {
                        NSView *view = (NSView *)targetObj;
                        if (task.taskType == LookinStaticAsyncUpdateTaskTypeGroupScreenshot) {
                            detail.groupScreenshot = [view lks_macGroupScreenshotWithLowQuality:NO];
                        } else if (task.taskType == LookinStaticAsyncUpdateTaskTypeSoloScreenshot) {
                            detail.soloScreenshot = [view lks_macSoloScreenshotWithLowQuality:NO];
                        }
                    } else if ([targetObj isKindOfClass:[NSWindow class]]) {
                        NSWindow *window = (NSWindow *)targetObj;
                        if (task.taskType == LookinStaticAsyncUpdateTaskTypeGroupScreenshot) {
                            detail.groupScreenshot = [window.contentView lks_macGroupScreenshotWithLowQuality:NO];
                        } else if (task.taskType == LookinStaticAsyncUpdateTaskTypeSoloScreenshot) {
                            detail.soloScreenshot = [window.contentView lks_macGroupScreenshotWithLowQuality:NO];
                        }
                    }
                    if (task.attrRequest != LookinDetailUpdateTaskAttrRequest_NotNeed) {
                        detail.attributesGroupList = [LKS_MacAttributeMaker attributeGroupsForObject:targetObj];
                    }
                    [details addObject:detail];
                }

                LookinConnectionResponseAttachment *attachment = [LookinConnectionResponseAttachment new];
                attachment.data = details;
                attachment.dataTotalCount = responsesDataTotalCount;
                attachment.currentDataCount = details.count;
                [self _sendData:attachment frameOfType:type tag:tag];
                [details removeAllObjects];
                }
            }
            NSLog(@"send LookinRequestTypeHierarchyDetails ");
        });
    } else if (type == LookinRequestTypeInbuiltAttrModification) {
        dispatch_async(dispatch_get_main_queue(), ^{
            LookinAttributeModification *modification = object;
            NSObject *targetObj = [NSObject lks_objectWithOid:modification.targetOid];
            
            if (targetObj && modification.setterSelector) {
                if ([targetObj respondsToSelector:modification.setterSelector]) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
#if TARGET_OS_MAC
                    if (modification.attrType == LookinAttrTypeCGRect) {
                        CGRect rect = [(NSValue *)modification.value rectValue];
                        if ([targetObj isKindOfClass:[NSView class]]) {
                            NSView *view = (NSView *)targetObj;
                            NSView *superview = view.superview;
                            if (superview && !superview.isFlipped) {
                                CGFloat originalY = NSHeight(superview.bounds) - NSMaxY(rect);
                                NSRect macRect = NSMakeRect(rect.origin.x, originalY, rect.size.width, rect.size.height);
                                [targetObj performSelector:modification.setterSelector withObject:[NSValue valueWithRect:macRect]];
                            } else {
                                [targetObj performSelector:modification.setterSelector withObject:[NSValue valueWithRect:NSRectFromCGRect(rect)]];
                            }
                        } else {
                            [targetObj performSelector:modification.setterSelector withObject:modification.value];
                        }
                    } else if (modification.attrType == LookinAttrTypeCGSize) {
                        [targetObj performSelector:modification.setterSelector withObject:modification.value];
                    } else if (modification.attrType == LookinAttrTypeUIColor) {
                        [targetObj performSelector:modification.setterSelector withObject:modification.value];
                    } else if (modification.attrType == LookinAttrTypeFloat || modification.attrType == LookinAttrTypeFloat) {
                        CGFloat f = [(NSNumber *)modification.value floatValue];
                        NSInvocation *inv = [NSInvocation invocationWithMethodSignature:[targetObj methodSignatureForSelector:modification.setterSelector]];
                        inv.selector = modification.setterSelector;
                        inv.target = targetObj;
                        [inv setArgument:&f atIndex:2];
                        [inv invoke];
                    } else if (modification.attrType == LookinAttrTypeBOOL) {
                        BOOL b = [(NSNumber *)modification.value boolValue];
                        NSInvocation *inv = [NSInvocation invocationWithMethodSignature:[targetObj methodSignatureForSelector:modification.setterSelector]];
                        inv.selector = modification.setterSelector;
                        inv.target = targetObj;
                        [inv setArgument:&b atIndex:2];
                        [inv invoke];
                    } else {
                        [targetObj performSelector:modification.setterSelector withObject:modification.value];
                    }
#endif
#pragma clang diagnostic pop
                }
            }
            
            LookinConnectionResponseAttachment *attachment = [LookinConnectionResponseAttachment new];
            LookinDisplayItemDetail *detail = [LookinDisplayItemDetail new];
            detail.displayItemOid = modification.targetOid;
            attachment.data = detail;
            [self _sendData:attachment frameOfType:type tag:tag];
            NSLog(@"send LookinRequestTypeInbuiltAttrModification ");

        });
    }
}

- (void)ioFrameChannel:(Lookin_PTChannel*)channel didAcceptConnection:(Lookin_PTChannel*)otherChannel fromAddress:(Lookin_PTAddress*)address {
    NSLog(@"LookinServerMac - acceptConnection");
    Lookin_PTChannel *previousChannel = self.peerChannel;
    self.peerChannel = otherChannel;
    [previousChannel cancel];
}

- (void)ioFrameChannel:(Lookin_PTChannel*)channel didEndWithError:(NSError*)error {
    if (self.peerChannel != channel) {
        return;
    }
    NSLog(@"LookinServerMac - channel DidEndWithError:%@", error);
    [self searchPortToListenIfNoConnection];
}

@end
