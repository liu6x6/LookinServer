#ifdef SHOULD_COMPILE_LOOKIN_SERVER 

//
//  UIViewController+LookinServer.h
//  LookinServer
//
//  Created by Li Kai on 2019/4/22.
//  https://lookin.work
//

#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#elif TARGET_OS_MAC
#import <AppKit/AppKit.h>
#endif

@interface UIViewController (LookinServer)

+ (UIViewController *)lks_visibleViewController;

@end

#endif /* SHOULD_COMPILE_LOOKIN_SERVER */
