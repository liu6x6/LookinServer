import Foundation
import AppKit
import LookinServerMac

print("Test Script Started...")
let items = LKS_MacHierarchyMaker.makeHierarchyItems()
print("Got \(items.count) window items.")
