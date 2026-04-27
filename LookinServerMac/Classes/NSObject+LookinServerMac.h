#import <Foundation/Foundation.h>

@interface NSObject (LookinServerMac)

- (unsigned long)lks_registerOid;
- (unsigned long)lks_oid;

+ (NSObject *)lks_objectWithOid:(unsigned long)oid;

@end