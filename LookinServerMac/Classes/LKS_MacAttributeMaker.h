#import <Foundation/Foundation.h>

@class LookinAttributesGroup;

@interface LKS_MacAttributeMaker : NSObject

+ (NSArray<LookinAttributesGroup *> *)attributeGroupsForObject:(NSObject *)object;

@end
