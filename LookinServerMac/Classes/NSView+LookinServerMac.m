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

@end
