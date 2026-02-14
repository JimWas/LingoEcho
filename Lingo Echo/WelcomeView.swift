//
//  WelcomeView.swift
//  Lingo Echo
//
//  Created by Jim Washkau on 2/14/26.
//

import SwiftUI
import AppTrackingTransparency

struct WelcomeView: View {
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false
    @Binding var didRequestTracking: Bool

    var body: some View {
        VStack(spacing: 0) {
            TabView {
                WelcomePage(
                    title: "Welcome to LingoEcho",
                    subtitle: "Practice essential phrases and play your recordings when you need them.",
                    systemImage: "globe"
                )

                WelcomePage(
                    title: "Pick a Language",
                    subtitle: "Switch between English, Korean, Japanese, and Spanish anytime.",
                    systemImage: "character.bubble"
                )

                WelcomePage(
                    title: "Record and Replay",
                    subtitle: "Tap Record for a phrase, then Play it back to communicate clearly.",
                    systemImage: "mic"
                )

                WelcomePage(
                    title: "Pronounce With Confidence",
                    subtitle: "Phonetic spellings help you say each phrase correctly.",
                    systemImage: "textformat.abc"
                )
            }
            .tabViewStyle(.page)

            HStack(spacing: 12) {
                Button {
                    hasSeenWelcome = true
                } label: {
                    Text("Skip")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                Button {
                    hasSeenWelcome = true
                } label: {
                    Text("Get Started")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 20)
        }
        .onAppear {
            requestTrackingIfNeeded()
        }
    }

    private func requestTrackingIfNeeded() {
        guard !didRequestTracking else { return }
        didRequestTracking = true
        ATTrackingManager.requestTrackingAuthorization { _ in }
    }
}

private struct WelcomePage: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: systemImage)
                .font(.system(size: 56, weight: .semibold))
                .foregroundStyle(.green)

            Text(title)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            Text(subtitle)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            Spacer()
        }
        .padding(.top, 32)
    }
}

#Preview {
    WelcomeView(didRequestTracking: .constant(false))
}
