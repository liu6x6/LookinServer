#import "LKS_MacHierarchyMaker.h"
#import "NSView+LookinServerMac.h"
#import "LKS_MacAdapter.h"
#import "LookinDisplayItem.h"
#import "LookinObject.h"
//#import "NSObject+LookinServerMac.h"
#import "NSObject+LookinServer.h"

@implementation LKS_MacHierarchyMaker

+ (NSArray *)makeHierarchyItems {
    NSMutableArray *windowItems = [NSMutableArray array];
    NSArray<NSWindow *> *windows = [LKS_MacAdapter allWindows];
    
    for (NSWindow *window in windows) {
        [self _logHierarchyForWindow:window];

        LookinDisplayItem *windowItem = [[LookinDisplayItem alloc] init];
        windowItem.viewObject = [LookinObject instanceWithObject:window];
        windowItem.shouldCaptureImage = YES;
        if (window.title.length > 0) {
            windowItem.customDisplayTitle = window.title;
        }
        // 注册并获取 OID
        [window lks_registerOid];
        
        NSView *contentView = window.contentView;
        if (contentView) {
            windowItem.frame = NSMakeRect(0, 0, contentView.bounds.size.width, contentView.bounds.size.height);
            windowItem.bounds = contentView.bounds;
            windowItem.isHidden = !window.isVisible;
            windowItem.alpha = 1;
            id contentItem = [self _buildItemFromView:contentView];
            windowItem.subitems = @[contentItem];
        }
        [windowItems addObject:windowItem];
    }
    
    return windowItems;
}

+ (void)_logHierarchyForWindow:(NSWindow *)window {
    NSLog(@"LookinServerMac - Window %@ title=%@ frame=%@ visible=%@ contentView=%@",
          @(window.windowNumber),
          window.title,
          NSStringFromRect(window.frame),
          @(window.isVisible),
          NSStringFromClass(window.contentView.class));
    [self _logView:window.contentView indent:0];
    [self _logLayer:window.contentView.layer indent:0];
}

+ (void)_logView:(NSView *)view indent:(NSUInteger)indent {
    if (!view) {
        return;
    }
    NSString *prefix = [@"" stringByPaddingToLength:indent * 2 withString:@" " startingAtIndex:0];
    NSLog(@"LookinServerMac - %@View %@ frame=%@ bounds=%@ hidden=%@ alpha=%@ wantsLayer=%@ layer=%@ subviews=%@",
          prefix,
          NSStringFromClass(view.class),
          NSStringFromRect(view.frame),
          NSStringFromRect(view.bounds),
          @(view.isHidden),
          @(view.alphaValue),
          @(view.wantsLayer),
          view.layer ? NSStringFromClass(view.layer.class) : @"nil",
          @(view.subviews.count));
    for (NSView *subview in view.subviews) {
        [self _logView:subview indent:indent + 1];
    }
}

+ (void)_logLayer:(CALayer *)layer indent:(NSUInteger)indent {
    if (!layer) {
        return;
    }
    NSString *prefix = [@"" stringByPaddingToLength:indent * 2 withString:@" " startingAtIndex:0];
    NSLog(@"LookinServerMac - %@Layer %@ frame=%@ bounds=%@ hidden=%@ opacity=%@ sublayers=%@",
          prefix,
          NSStringFromClass(layer.class),
          NSStringFromRect(NSRectFromCGRect(layer.frame)),
          NSStringFromRect(NSRectFromCGRect(layer.bounds)),
          @(layer.isHidden),
          @(layer.opacity),
          @(layer.sublayers.count));
    for (CALayer *sublayer in layer.sublayers) {
        [self _logLayer:sublayer indent:indent + 1];
    }
}

+ (LookinDisplayItem *)_buildItemFromView:(NSView *)view {
    LookinDisplayItem *item = [[LookinDisplayItem alloc] init];
    item.viewObject = [LookinObject instanceWithObject:view];
    item.shouldCaptureImage = YES;
    // 注册并获取 OID
    [view lks_registerOid];
    
    // 1. 设置基础属性，强制应用左上角坐标映射
    item.frame = [view lks_getTopLeftFrame];
    item.bounds = view.bounds;
    item.isHidden = view.isHidden;
    item.alpha = view.alphaValue;
    
    // 2. 递归遍历 subviews
    NSMutableArray *subitems = [NSMutableArray arrayWithCapacity:view.subviews.count];
    for (NSView *subview in view.subviews) {
        id subitem = [self _buildItemFromView:subview];
        [subitems addObject:subitem];
    }
    item.subitems = subitems;
    
    return item;
}

@end
