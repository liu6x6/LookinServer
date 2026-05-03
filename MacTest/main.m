#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import "LookinDisplayItem.h"
#import "LookinObject.h"
#import "LKS_MacHierarchyMaker.h"
#import "LKS_MacConnectionManager.h"
#import "LookinDisplayItem.h"

void printItem(LookinDisplayItem *item, NSString *indent) {
    NSLog(@"%@- %@ (frame: %@)", indent, item.viewObject.classChainList.firstObject, NSStringFromRect(item.frame));
    for (LookinDisplayItem *sub in item.subitems) {
        printItem(sub, [indent stringByAppendingString:@"  "]);
    }
}

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        [LKS_MacConnectionManager sharedInstance]; // Start listening!
        
        NSRect frame = NSMakeRect(0, 0, 800, 600);
        NSWindow *window = [[NSWindow alloc] initWithContentRect:frame styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
        [window makeKeyAndOrderFront:nil];
        
        NSView *redView = [[NSView alloc] initWithFrame:NSMakeRect(10, 10, 100, 100)];
        [window.contentView addSubview:redView];
        
        NSView *blueView = [[NSView alloc] initWithFrame:NSMakeRect(690, 490, 100, 100)];
        [window.contentView addSubview:blueView];
        
        NSLog(@"==== Start parsing Mac view hierarchy ====");
        NSArray *items = [LKS_MacHierarchyMaker makeHierarchyItems];
        
        for (LookinDisplayItem *item in items) {
            printItem(item, @"");
        }
        NSLog(@"==== Done ====");
        
        // Keep the app running to test the connection
        [[NSApplication sharedApplication] run];
    }
    return 0;
}
