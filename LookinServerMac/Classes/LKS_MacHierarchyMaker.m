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
        LookinDisplayItem *windowItem = [[LookinDisplayItem alloc] init];
        windowItem.viewObject = [LookinObject instanceWithObject:window];
        windowItem.shouldCaptureImage = YES;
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
