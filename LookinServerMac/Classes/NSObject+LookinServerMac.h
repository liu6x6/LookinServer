#import <Foundation/Foundation.h>
@class LookinIvarTrace;

@interface NSObject (LookinServerMac)

- (unsigned long)lks_registerOid;
- (unsigned long)lks_oid;
+ (NSObject *)lks_objectWithOid:(unsigned long)oid;

- (NSArray<NSString *> *)lks_classChainList;
@property(nonatomic, copy) NSString *lks_specialTrace;
@property(nonatomic, copy) NSArray<LookinIvarTrace *> *lks_ivarTraces;

@end