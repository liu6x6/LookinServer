#import "LKS_MacAdapter.h"

@implementation LKS_MacAdapter

+ (NSArray<NSWindow *> *)allWindows {
    return [NSApplication sharedApplication].windows;
}

+ (CGFloat)mainScreenScale {
    return [[NSScreen mainScreen] backingScaleFactor];
}

@end
