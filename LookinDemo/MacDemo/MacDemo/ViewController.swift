//
//  ViewController.swift
//  MacDemo
//
//  Created by 刘小龙 on 2026-05-03.
//

import Cocoa

class ViewController: NSViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        let layer = self.view.layer
        layer?.backgroundColor = NSColor.lightGray.cgColor
        // Do any additional setup after loading the view.
    }

    override var representedObject: Any? {
        didSet {
        // Update the view, if already loaded.
        }
    }


}

