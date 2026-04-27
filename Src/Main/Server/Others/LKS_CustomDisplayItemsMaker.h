#ifdef SHOULD_COMPILE_LOOKIN_SERVER

//
//  LKS_CustomDisplayItemsMaker.h
//  LookinServer
//
//  Created by likai.123 on 2023/11/1.
//

#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#elif TARGET_OS_MAC
#import <AppKit/AppKit.h>
#endif

@class LookinDisplayItem;

@interface LKS_CustomDisplayItemsMaker : NSObject

- (instancetype)initWithLayer:(CALayer *)layer saveAttrSetter:(BOOL)saveAttrSetter;

- (NSArray<LookinDisplayItem *> *)make;

@end

#endif /* SHOULD_COMPILE_LOOKIN_SERVER */
