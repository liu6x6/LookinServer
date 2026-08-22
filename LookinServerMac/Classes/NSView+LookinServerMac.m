#import "NSView+LookinServerMac.h"

@implementation NSView (LookinServerMac)

- (CGRect)lks_getTopLeftFrame {
    NSRect originalFrame = self.frame;
    NSView *superview = self.superview;
    
    if (superview && !superview.isFlipped) {
        CGFloat flippedY = NSHeight(superview.bounds) - NSMaxY(originalFrame);
        return CGRectMake(originalFrame.origin.x, flippedY, originalFrame.size.width, originalFrame.size.height);
    }
    
    return NSRectToCGRect(originalFrame);
}

- (NSImage *)lks_macGroupScreenshotWithLowQuality:(BOOL)lowQuality {
    NSRect bounds = self.bounds;
    if (NSIsEmptyRect(bounds)) {
        return nil;
    }

    NSBitmapImageRep *bitmap = [self bitmapImageRepForCachingDisplayInRect:bounds];
    if (!bitmap) {
        return nil;
    }
    [self cacheDisplayInRect:bounds toBitmapImageRep:bitmap];

    NSImage *image = [[NSImage alloc] initWithSize:bounds.size];
    [image addRepresentation:bitmap];
    return image;
}

- (NSImage *)lks_macSoloScreenshotWithLowQuality:(BOOL)lowQuality {
    NSMutableArray<NSView *> *visibleSubviews = [NSMutableArray array];
    for (NSView *subview in self.subviews) {
        if (!subview.isHidden) {
            subview.hidden = YES;
            [visibleSubviews addObject:subview];
        }
    }

    NSImage *image = [self lks_macGroupScreenshotWithLowQuality:lowQuality];

    for (NSView *subview in visibleSubviews) {
        subview.hidden = NO;
    }
    return image;
}

@end
