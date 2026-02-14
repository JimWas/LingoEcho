//
//  ContentView.swift
//  Lingo Echo
//
//  Created by Jim Washkau on 2/14/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = LingoEchoViewModel()
    @EnvironmentObject private var premiumManager: PremiumManager
    @State private var showingSettings = false
    @State private var showingPaywall = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    progressBar
                    languagePicker

                    LazyVStack(alignment: .leading, spacing: 16) {
                        ForEach(PhraseCategory.allCases) { category in
                            let phrases = viewModel.phrases.filter { $0.category == category }
                            if category.isPremium && !premiumManager.isPremium {
                                SectionHeader(title: category.rawValue + " · Premium")
                                PremiumLockedCard {
                                    showingPaywall = true
                                }
                            } else if !phrases.isEmpty {
                                SectionHeader(title: category.rawValue)
                                ForEach(phrases) { phrase in
                                    PhraseCard(
                                        phrase: phrase,
                                        language: viewModel.selectedLanguage,
                                        isRecording: viewModel.recordingPhraseID == phrase.id,
                                        recordingLevel: viewModel.recordingPhraseID == phrase.id ? viewModel.recordingLevel : 0,
                                        hasRecording: viewModel.hasRecording(for: phrase),
                                        onRecordTapped: {
                                            viewModel.toggleRecording(for: phrase)
                                        },
                                        onPlayTapped: {
                                            viewModel.playRecording(for: phrase)
                                        },
                                        onSpeakTapped: {
                                            viewModel.speak(phrase: phrase, language: viewModel.selectedLanguage)
                                        }
                                    )
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                }
            }
            #if os(iOS)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            #endif
            .sheet(isPresented: $showingSettings) {
                SettingsView()
                    .environmentObject(premiumManager)
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
                    .environmentObject(premiumManager)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(viewModel.selectedLanguage.displayName)
                .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                .foregroundStyle(Color(.label))
            Text("Record your voice for each phrase and play it back anytime.")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(Color(.secondaryLabel))
        }
    }

    private var progressBar: some View {
        let total = viewModel.phrases.count
        let recorded = viewModel.phrases.filter { viewModel.hasRecording(for: $0) }.count
        let progress = total == 0 ? 0 : Double(recorded) / Double(total)

        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Learning Progress")
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(Color(.secondaryLabel))
                Spacer()
                Text("\(recorded)/\(total)")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(Color(.secondaryLabel))
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.secondarySystemGroupedBackground))
                        .frame(height: 8)
                    Capsule()
                        .fill(Color.mint)
                        .frame(width: max(8, CGFloat(progress) * proxy.size.width), height: 8)
                        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: recorded)
                }
            }
            .frame(height: 8)
        }
        .padding(.top, 2)
    }

    private var languagePicker: some View {
        Picker("Language", selection: $viewModel.selectedLanguage) {
            ForEach(Language.allCases) { language in
                Text(language.displayName).tag(language)
            }
        }
        .pickerStyle(.segmented)
        .tint(.mint)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .padding(.top, 4)
        .padding(.bottom, 8)
    }
}

private struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(.headline, design: .rounded).weight(.semibold))
            .foregroundStyle(Color(.secondaryLabel))
            .padding(.top, 6)
    }
}

private struct PhraseCard: View {
    let phrase: Phrase
    let language: Language
    let isRecording: Bool
    let recordingLevel: Double
    let hasRecording: Bool
    let onRecordTapped: () -> Void
    let onPlayTapped: () -> Void
    let onSpeakTapped: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)

            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(phrase.english)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(.label))

                    Text(phrase.translation(for: language))
                        .font(.system(size: 19, weight: .medium, design: .rounded))
                        .foregroundStyle(Color(.secondaryLabel))

                    if let phonetic = phrase.phonetic(for: language) {
                        Text(phonetic)
                            .font(.system(size: 14, weight: .light, design: .rounded))
                            .foregroundStyle(Color(.tertiaryLabel).opacity(0.7))
                    }
                }

                if isRecording {
                    RecordingVisualizer(level: recordingLevel)
                        .frame(height: 20)
                }

                HStack(spacing: 12) {
                    Button(action: onRecordTapped) {
                        HStack {
                            Image(systemName: isRecording ? "stop.circle.fill" : "record.circle")
                            Text(recordLabel)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryCapsuleButtonStyle(accent: .mint, isActive: isRecording))
                    .overlay {
                        if isRecording {
                            PulseRing(color: .mint)
                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        if hasRecording && !isRecording {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 10, height: 10)
                                .offset(x: -6, y: -6)
                        }
                    }

                    Button(action: onPlayTapped) {
                        HStack {
                            Image(systemName: "play.circle")
                            Text("Play")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(OutlineCapsuleButtonStyle(accent: .mint))
                    .opacity(hasRecording ? 1.0 : 0.35)
                    .disabled(!hasRecording)
                }

                Button(action: onSpeakTapped) {
                    HStack {
                        Image(systemName: "speaker.wave.2.fill")
                        Text("Speak")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(SpringyCapsuleButtonStyle(accent: .mint, isProminent: false))

                Text(hasRecording ? "Recorded" : "Not recorded yet")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Color(.secondaryLabel))
            }
            .padding(12)
        }
        .accessibilityElement(children: .combine)
    }

    private var recordLabel: String {
        if isRecording { return "Stop" }
        if hasRecording { return "Recorded ✓" }
        return "Record"
    }
}

private struct PremiumLockedCard: View {
    let onUpgradeTapped: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)

            HStack(spacing: 12) {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.mint)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Unlock this pack with Premium")
                        .font(.system(.headline, design: .rounded).weight(.semibold))
                    Text("Travel, Medical, Transportation, and Business phrases")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(Color(.secondaryLabel))
                }
                Spacer()
                Button("Upgrade") {
                    onUpgradeTapped()
                }
                .buttonStyle(SpringyCapsuleButtonStyle(accent: .mint, isProminent: true))
            }
            .padding(16)
        }
    }
}

private struct PrimaryCapsuleButtonStyle: ButtonStyle {
    let accent: Color
    let isActive: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded).weight(.semibold))
            .foregroundStyle(Color.white)
            .padding(.vertical, 8)
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(accent)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .scaleEffect(isActive ? 0.98 : 1.0)
            .animation(.spring(response: 0.35, dampingFraction: 0.5), value: isActive)
    }
}

private struct OutlineCapsuleButtonStyle: ButtonStyle {
    let accent: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded).weight(.semibold))
            .foregroundStyle(accent)
            .padding(.vertical, 8)
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(.systemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(accent, lineWidth: 1.5)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

private struct PulseRing: View {
    let color: Color
    @State private var animate = false

    var body: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .stroke(color.opacity(0.7), lineWidth: 2)
            .scaleEffect(animate ? 1.06 : 0.96)
            .opacity(animate ? 0.0 : 1.0)
            .onAppear {
                withAnimation(.easeOut(duration: 0.9).repeatForever(autoreverses: false)) {
                    animate = true
                }
            }
    }
}

private struct RecordingVisualizer: View {
    let level: Double

    var body: some View {
        HStack(alignment: .center, spacing: 4) {
            ForEach(0..<10, id: \.self) { index in
                Capsule()
                    .fill(index < barCount ? Color.mint : Color.mint.opacity(0.2))
                    .frame(width: 10, height: barHeight(for: index))
                    .animation(.easeInOut(duration: 0.1), value: level)
            }
        }
    }

    private var barCount: Int {
        max(1, Int(level * 10))
    }

    private func barHeight(for index: Int) -> CGFloat {
        let base: CGFloat = 6
        let maxHeight: CGFloat = 18
        let normalized = CGFloat(min(1, level + Double(index) * 0.03))
        return base + (maxHeight - base) * normalized
    }
}

#Preview {
    ContentView()
        .environmentObject(PremiumManager())
}
