//
//  AppDelegate.swift
//  MacDemo
//
//  Created by 刘小龙 on 2026-05-03.
//

import Cocoa
import LookinServerMac


@main
class AppDelegate: NSObject, NSApplicationDelegate {

    


    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // Insert code here to initialize your application
        // 启动本地监听服务
        LKS_MacConnectionManager.sharedInstance()
    }

    func applicationWillTerminate(_ aNotification: Notification) {
        // Insert code here to tear down your application
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }


}

