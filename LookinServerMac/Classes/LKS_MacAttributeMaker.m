#import "LKS_MacAttributeMaker.h"
#import <AppKit/AppKit.h>
#import "LookinAttributesGroup.h"
#import "LookinAttributesSection.h"
#import "LookinAttribute.h"

@implementation LKS_MacAttributeMaker

+ (NSArray<LookinAttributesGroup *> *)attributeGroupsForObject:(NSObject *)object {
    LookinAttributesGroup *group = [LookinAttributesGroup new];
    group.identifier = LookinAttrGroup_UserCustom;
    group.userCustomTitle = @"macOS View";

    NSMutableArray<LookinAttributesSection *> *sections = [NSMutableArray array];
    [self addAttributeWithTitle:@"Class" type:LookinAttrTypeNSString value:NSStringFromClass(object.class) toSections:sections];

    if ([object isKindOfClass:NSView.class]) {
        NSView *view = (NSView *)object;
        [self addAttributeWithTitle:@"Frame" type:LookinAttrTypeCGRect value:[NSValue valueWithRect:view.frame] toSections:sections];
        [self addAttributeWithTitle:@"Bounds" type:LookinAttrTypeCGRect value:[NSValue valueWithRect:view.bounds] toSections:sections];
        [self addAttributeWithTitle:@"Hidden" type:LookinAttrTypeBOOL value:@(view.isHidden) toSections:sections];
        [self addAttributeWithTitle:@"Alpha" type:LookinAttrTypeFloat value:@(view.alphaValue) toSections:sections];
        [self addAttributeWithTitle:@"Layer-backed" type:LookinAttrTypeBOOL value:@(view.wantsLayer) toSections:sections];
    } else if ([object isKindOfClass:NSWindow.class]) {
        NSWindow *window = (NSWindow *)object;
        [self addAttributeWithTitle:@"Frame" type:LookinAttrTypeCGRect value:[NSValue valueWithRect:window.frame] toSections:sections];
        [self addAttributeWithTitle:@"Title" type:LookinAttrTypeNSString value:window.title ?: @"" toSections:sections];
        [self addAttributeWithTitle:@"Visible" type:LookinAttrTypeBOOL value:@(window.isVisible) toSections:sections];
    }

    group.attrSections = sections;
    return sections.count ? @[group] : @[];
}

+ (void)addAttributeWithTitle:(NSString *)title
                         type:(LookinAttrType)type
                        value:(id)value
                   toSections:(NSMutableArray<LookinAttributesSection *> *)sections {
    LookinAttribute *attribute = [LookinAttribute new];
    attribute.identifier = LookinAttr_UserCustom;
    attribute.displayTitle = title;
    attribute.attrType = type;
    attribute.value = value;

    LookinAttributesSection *section = [LookinAttributesSection new];
    section.identifier = LookinAttrSec_UserCustom;
    section.attributes = @[attribute];
    [sections addObject:section];
}

@end
