#import <AppKit/AppKit.h>

@interface NSView (LookinServerMac)

- (CGRect)lks_getTopLeftFrame;
- (NSImage *)lks_macGroupScreenshotWithLowQuality:(BOOL)lowQuality;
- (NSImage *)lks_macSoloScreenshotWithLowQuality:(BOOL)lowQuality;

@end
