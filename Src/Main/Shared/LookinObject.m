#ifdef SHOULD_COMPILE_LOOKIN_SERVER 

#import "LookinObject.h"
#import "LookinIvarTrace.h"
#import "NSArray+Lookin.h"
#import "NSString+Lookin.h"
#import "NSObject+Lookin.h"

#if TARGET_OS_IPHONE
#import "NSObject+LookinServer.h"
#elif TARGET_OS_MAC
#import "NSObject+LookinServerMac.h"
#endif

@implementation LookinObject

+ (instancetype)instanceWithObject:(NSObject *)object {
    LookinObject *lookinObj = [LookinObject new];
    lookinObj.oid = [object lks_registerOid];
    lookinObj.memoryAddress = [NSString stringWithFormat:@"%p", object];
    lookinObj.classChainList = [object lks_classChainList];
    lookinObj.specialTrace = object.lks_specialTrace;
    lookinObj.ivarTraces = object.lks_ivarTraces;
    return lookinObj;
}

- (NSString *)rawClassName {
    return self.classChainList.firstObject;
}

- (id)copyWithZone:(NSZone *)zone {
    LookinObject *obj = [[LookinObject allocWithZone:zone] init];
    obj.oid = self.oid;
    obj.memoryAddress = self.memoryAddress;
    obj.classChainList = self.classChainList;
    obj.specialTrace = self.specialTrace;
    obj.ivarTraces = self.ivarTraces;
    return obj;
}

- (instancetype)initWithCoder:(NSCoder *)aDecoder {
    if (self = [super init]) {
        self.oid = [aDecoder decodeInt64ForKey:@"oid"];
        self.memoryAddress = [aDecoder decodeObjectForKey:@"memoryAddress"];
        self.classChainList = [aDecoder decodeObjectForKey:@"classChainList"];
        self.specialTrace = [aDecoder decodeObjectForKey:@"specialTrace"];
        self.ivarTraces = [aDecoder decodeObjectOfClasses:[NSSet setWithArray:@[NSArray.class, [LookinIvarTrace class]]] forKey:@"ivarTraces"];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeInt64:self.oid forKey:@"oid"];
    [aCoder encodeObject:self.memoryAddress forKey:@"memoryAddress"];
    [aCoder encodeObject:self.classChainList forKey:@"classChainList"];
    [aCoder encodeObject:self.specialTrace forKey:@"specialTrace"];
    [aCoder encodeObject:self.ivarTraces forKey:@"ivarTraces"];
}

+ (BOOL)supportsSecureCoding { return YES; }

@end

#endif /* SHOULD_COMPILE_LOOKIN_SERVER */
