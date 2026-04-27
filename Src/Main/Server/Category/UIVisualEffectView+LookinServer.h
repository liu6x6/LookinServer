#ifdef SHOULD_COMPILE_LOOKIN_SERVER 

//
//  UIVisualEffectView+LookinServer.h
//  LookinServer
//
//  Created by Li Kai on 2019/10/8.
//  https://lookin.work
//

#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#elif TARGET_OS_MAC
#import <AppKit/AppKit.h>
#endif

@interface UIVisualEffectView (LookinServer)

- (void)setLks_blurEffectStyleNumber:(NSNumber *)lks_blurEffectStyleNumber;

- (NSNumber *)lks_blurEffectStyleNumber;

@end

#endif /* SHOULD_COMPILE_LOOKIN_SERVER */
