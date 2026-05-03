#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import "LookinDisplayItem.h"

@class LookinDisplayItem;

@interface LKS_MacHierarchyMaker : NSObject

+ (NSArray<LookinDisplayItem *> *)makeHierarchyItems;

@end
