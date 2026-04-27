#import "NSObject+LookinServerMac.h"
#import "NSObject+Lookin.h"
#import "LKS_ObjectRegistry.h"
#import <objc/runtime.h>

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

- (NSArray<NSString *> *)lks_classChainList {
    NSMutableArray *array = [NSMutableArray array];
    Class curr = self.class;
    while (curr) {
        [array addObject:NSStringFromClass(curr)];
        curr = class_getSuperclass(curr);
    }
    return array.copy;
}

- (void)setLks_specialTrace:(NSString *)lks_specialTrace {
    [self lookin_bindObject:lks_specialTrace forKey:@"lks_specialTrace"];
}
- (NSString *)lks_specialTrace {
    return [self lookin_getBindObjectForKey:@"lks_specialTrace"];
}
- (void)setLks_ivarTraces:(NSArray *)lks_ivarTraces {
    [self lookin_bindObject:lks_ivarTraces.copy forKey:@"lks_ivarTraces"];
}
- (NSArray *)lks_ivarTraces {
    return [self lookin_getBindObjectForKey:@"lks_ivarTraces"];
}

@end