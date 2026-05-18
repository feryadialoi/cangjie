//
//  cangjieApp.swift
//  cangjie
//

import SwiftUI
import CoreText

@main
struct cangjieApp: App {
    init() {
        registerFonts()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }

    private func registerFonts() {
        let fonts = ["NotoSerifSC-Regular.otf"]
        for name in fonts {
            guard let url = Bundle.main.url(forResource: name, withExtension: nil) else {
                print("Font not found in bundle: \(name)")
                continue
            }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}
