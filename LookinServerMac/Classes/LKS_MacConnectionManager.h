#import <Foundation/Foundation.h>

@interface LKS_MacConnectionManager : NSObject

+ (instancetype)sharedInstance;
- (void)searchPortToListenIfNoConnection;

@end