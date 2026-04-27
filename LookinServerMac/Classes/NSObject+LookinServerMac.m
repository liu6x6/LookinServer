#import "NSObject+LookinServerMac.h"
#import "NSObject+Lookin.h"
#import "LKS_ObjectRegistry.h"

@implementation NSObject (LookinServerMac)

- (unsigned long)lks_registerOid {
    unsigned long oid = [self lks_oid];
    if (oid == 0) {
        oid = [[LKS_ObjectRegistry sharedInstance] addObject:self];
        [self lookin_bindObject:@(oid) forKey:@"lks_oid"];
    }
    return oid;
}

- (unsigned long)lks_oid {
    NSNumber *number = [self lookin_getBindObjectForKey:@"lks_oid"];
    return [number unsignedLongValue];
}

+ (NSObject *)lks_objectWithOid:(unsigned long)oid {
    return [[LKS_ObjectRegistry sharedInstance] objectWithOid:oid];
}

@end