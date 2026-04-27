#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>

@interface LKS_MacAdapter : NSObject

+ (NSArray<NSWindow *> *)allWindows;
+ (CGFloat)mainScreenScale;

@end
