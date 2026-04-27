#import "CALayer+LookinServerMac.h"
#import "LKS_MacAdapter.h"

@implementation CALayer (LookinServerMac)

- (NSImage *)lks_macGroupScreenshotWithLowQuality:(BOOL)lowQuality {
    CGFloat scale = [LKS_MacAdapter mainScreenScale];
    CGSize size = self.bounds.size;
    if (size.width <= 0 || size.height <= 0) return nil;

    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL
                                                                      pixelsWide:size.width * scale
                                                                      pixelsHigh:size.height * scale
                                                                   bitsPerSample:8
                                                                 samplesPerPixel:4
                                                                        hasAlpha:YES
                                                                        isPlanar:NO
                                                                  colorSpaceName:NSCalibratedRGBColorSpace
                                                                    bitmapFormat:NSAlphaFirstBitmapFormat
                                                                     bytesPerRow:0
                                                                    bitsPerPixel:0];
    [rep setSize:size];

    NSGraphicsContext *context = [NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
    [NSGraphicsContext saveGraphicsState];
    [NSGraphicsContext setCurrentContext:context];
    
    [self renderInContext:[context CGContext]];
    
    [NSGraphicsContext restoreGraphicsState];

    NSImage *image = [[NSImage alloc] initWithSize:size];
    [image addRepresentation:rep];
    return image;
}

- (NSImage *)lks_macSoloScreenshotWithLowQuality:(BOOL)lowQuality {
    if (!self.sublayers.count) return nil;
    
    NSArray<CALayer *> *sublayers = [self.sublayers copy];
    NSMutableArray<CALayer *> *visibleSublayers = [NSMutableArray arrayWithCapacity:sublayers.count];
    [sublayers enumerateObjectsUsingBlock:^(__kindof CALayer * _Nonnull sublayer, NSUInteger idx, BOOL * _Nonnull stop) {
        if (!sublayer.hidden) {
            sublayer.hidden = YES;
            [visibleSublayers addObject:sublayer];
        }
    }];
    
    NSImage *image = [self lks_macGroupScreenshotWithLowQuality:lowQuality];
    
    [visibleSublayers enumerateObjectsUsingBlock:^(CALayer * _Nonnull sublayer, NSUInteger idx, BOOL * _Nonnull stop) {
        sublayer.hidden = NO;
    }];
    
    return image;
}

@end
