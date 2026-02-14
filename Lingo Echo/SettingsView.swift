//
//  SettingsView.swift
//  Lingo Echo
//
//  Created by Jim Washkau on 2/14/26.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = true
    @EnvironmentObject private var premiumManager: PremiumManager
    @State private var showingPaywall = false

    var body: some View {
        NavigationStack {
            List {
                Section("Premium") {
                    if premiumManager.isPremium {
                        Label("Premium Active", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                        Text("Ads are disabled and all phrase packs are unlocked.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else {
                        Button("Upgrade to Premium") {
                            showingPaywall = true
                        }
                        Text("Unlock Travel, Medical, Transportation, Business packs and remove ads.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Tutorial") {
                    Button("Show Welcome Tutorial") {
                        hasSeenWelcome = false
                        dismiss()
                    }
                }

                Section("Permissions") {
                    Button("Request Microphone Access") {
                        LingoEchoViewModel().requestMicrophonePermissionIfNeeded()
                    }
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
                    .environmentObject(premiumManager)
            }
        }
    }
}

#Preview {
    SettingsView()
}
