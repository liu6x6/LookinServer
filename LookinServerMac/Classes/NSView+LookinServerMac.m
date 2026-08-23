#import "NSView+LookinServerMac.h"
#import "CALayer+LookinServerMac.h"

@implementation NSView (LookinServerMac)

- (BOOL)lks_isInsideSwiftUIHostingView {
    for (NSView *view = self; view; view = view.superview) {
        if ([NSStringFromClass(view.class) containsString:@"NSHostingView"]) {
            return YES;
        }
    }
    return NO;
}

- (NSImage *)lks_compositedWindowScreenshot {
    NSWindow *window = self.window;
    if (!window || window.windowNumber <= 0) {
        return nil;
    }

    CGImageRef windowImage = CGWindowListCreateImage(CGRectNull, kCGWindowListOptionIncludingWindow, window.windowNumber, kCGWindowImageBoundsIgnoreFraming | kCGWindowImageNominalResolution);
    if (!windowImage) {
        return nil;
    }

    NSRect rectInWindow = [self convertRect:self.bounds toView:nil];
    NSRect rectInScreen = [window convertRectToScreen:rectInWindow];
    NSRect windowFrame = window.frame;
    CGFloat scaleX = CGImageGetWidth(windowImage) / NSWidth(windowFrame);
    CGFloat scaleY = CGImageGetHeight(windowImage) / NSHeight(windowFrame);
    CGRect cropRect = CGRectMake((NSMinX(rectInScreen) - NSMinX(windowFrame)) * scaleX,
                                 (NSMaxY(windowFrame) - NSMaxY(rectInScreen)) * scaleY,
                                 NSWidth(rectInScreen) * scaleX,
                                 NSHeight(rectInScreen) * scaleY);
    cropRect = CGRectIntersection(cropRect, CGRectMake(0, 0, CGImageGetWidth(windowImage), CGImageGetHeight(windowImage)));
    CGImageRef croppedImage = CGRectIsEmpty(cropRect) ? nil : CGImageCreateWithImageInRect(windowImage, cropRect);
    CGImageRelease(windowImage);
    if (!croppedImage) {
        return nil;
    }

    NSImage *image = [[NSImage alloc] initWithCGImage:croppedImage size:self.bounds.size];
    CGImageRelease(croppedImage);
    return image;
}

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

    [self layoutSubtreeIfNeeded];
    [self displayIfNeeded];
    if ([self lks_isInsideSwiftUIHostingView]) {
        NSImage *image = [self lks_compositedWindowScreenshot];
        if (image) {
            return image;
        }
    }
    if (self.wantsLayer && self.layer) {
        return [self.layer lks_macGroupScreenshotWithLowQuality:lowQuality];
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

    [self layoutSubtreeIfNeeded];
    NSImage *image = [self lks_macGroupScreenshotWithLowQuality:lowQuality];

    for (NSView *subview in visibleSubviews) {
        subview.hidden = NO;
    }
    [self displayIfNeeded];
    return image;
}

@end
