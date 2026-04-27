#ifdef SHOULD_COMPILE_LOOKIN_SERVER 

#import <Foundation/Foundation.h>

@class LookinIvarTrace;

@interface LookinObject : NSObject <NSSecureCoding, NSCopying>

+ (instancetype)instanceWithObject:(NSObject *)object;

@property(nonatomic, assign) unsigned long oid;

@property(nonatomic, copy) NSString *memoryAddress;

@property(nonatomic, copy) NSArray<NSString *> *classChainList;

@property(nonatomic, copy) NSString *specialTrace;

@property(nonatomic, copy) NSArray<LookinIvarTrace *> *ivarTraces;

- (NSString *)rawClassName;

@end

#endif /* SHOULD_COMPILE_LOOKIN_SERVER */
