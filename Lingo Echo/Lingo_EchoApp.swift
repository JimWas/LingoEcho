//
//  Lingo_EchoApp.swift
//  Lingo Echo
//
//  Created by Jim Washkau on 2/14/26.
//

import SwiftUI

@main
struct Lingo_EchoApp: App {
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false
    @AppStorage("didRequestTracking") private var didRequestTracking = false
    @StateObject private var premiumManager = PremiumManager()

    var body: some Scene {
        WindowGroup {
            if hasSeenWelcome {
                ContentView()
                    .environmentObject(premiumManager)
            } else {
                WelcomeView(didRequestTracking: $didRequestTracking)
                    .environmentObject(premiumManager)
            }
        }
    }
}
