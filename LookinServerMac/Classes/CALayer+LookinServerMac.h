#import <QuartzCore/QuartzCore.h>
#import <AppKit/AppKit.h>

@interface CALayer (LookinServerMac)

- (NSImage *)lks_macGroupScreenshotWithLowQuality:(BOOL)lowQuality;
- (NSImage *)lks_macSoloScreenshotWithLowQuality:(BOOL)lowQuality;

@end
