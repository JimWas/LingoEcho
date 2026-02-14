//
//  LingoEchoViewModel.swift
//  Lingo Echo
//
//  Created by Jim Washkau on 2/14/26.
//

import Foundation
import AVFoundation
import Combine
#if os(iOS)
import UIKit
#endif

@MainActor
final class LingoEchoViewModel: NSObject, ObservableObject, AVAudioPlayerDelegate {
    @Published var selectedLanguage: Language = .english
    @Published var phrases: [Phrase] = []
    @Published var recordingPhraseID: String?
    @Published var recordingLevel: Double = 0

    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var meterTimer: Timer?
    private let speechSynthesizer = AVSpeechSynthesizer()

    override init() {
        super.init()
        loadPhrases()
        configureAudioSession()
        requestMicrophonePermissionIfNeeded()
    }

    func requestMicrophonePermissionIfNeeded() {
#if os(iOS)
        let session = AVAudioSession.sharedInstance()
        if session.recordPermission == .undetermined {
            session.requestRecordPermission { _ in }
        }
#endif
    }

    func toggleRecording(for phrase: Phrase) {
        if recordingPhraseID == phrase.id {
            stopRecording()
        } else {
            startRecording(for: phrase)
        }
    }

    func startRecording(for phrase: Phrase) {
        stopPlayback()

#if os(iOS)
        let session = AVAudioSession.sharedInstance()
        if session.recordPermission != .granted {
            requestMicrophonePermissionIfNeeded()
            return
        }
#endif

        do {
#if os(iOS)
            try session.setCategory(.playAndRecord, mode: .spokenAudio, options: [.defaultToSpeaker, .allowBluetooth])
            try session.setActive(true)
#endif

            let url = recordingURL(for: phrase)
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]

            let recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder.isMeteringEnabled = true
            recorder.record()

            self.recorder = recorder
            recordingPhraseID = phrase.id
            startMetering()
            triggerHaptic()
        } catch {
            stopRecording()
        }
    }

    func stopRecording() {
        recorder?.stop()
        recorder = nil
        stopMetering()
        recordingPhraseID = nil
        recordingLevel = 0
        triggerHaptic()
    }

    func playRecording(for phrase: Phrase) {
        stopRecording()

        let url = recordingURL(for: phrase)
        guard FileManager.default.fileExists(atPath: url.path) else { return }

        do {
#if os(iOS)
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: [])
            try session.setActive(true)
#endif

            player = try AVAudioPlayer(contentsOf: url)
            player?.delegate = self
            player?.volume = 1.0
            player?.prepareToPlay()
            player?.play()
            triggerHaptic()
        } catch {
            player = nil
        }
    }

    func hasRecording(for phrase: Phrase) -> Bool {
        let url = recordingURL(for: phrase)
        return FileManager.default.fileExists(atPath: url.path)
    }

    func speak(phrase: Phrase, language: Language) {
#if os(iOS)
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: phrase.translation(for: language))
        utterance.voice = AVSpeechSynthesisVoice(language: language.speechLocale)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
        speechSynthesizer.speak(utterance)
        triggerHaptic()
#endif
    }

    private func stopPlayback() {
        player?.stop()
        player = nil
    }

    private func startMetering() {
        stopMetering()
        meterTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self, let recorder = self.recorder else { return }
            recorder.updateMeters()
            let power = recorder.averagePower(forChannel: 0)
            let level = max(0, min(1, (power + 60) / 60))
            self.recordingLevel = Double(level)
        }
    }

    private func stopMetering() {
        meterTimer?.invalidate()
        meterTimer = nil
    }

    private func configureAudioSession() {
#if os(iOS)
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .spokenAudio, options: [])
            try session.setActive(true, options: [])
        } catch {
            // Best-effort; recording will re-attempt setup on demand.
        }
#endif
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        triggerHaptic()
    }

    private func triggerHaptic() {
#if os(iOS)
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
#endif
    }

    private func recordingURL(for phrase: Phrase) -> URL {
        let fileName = "\(selectedLanguage.code)_\(phrase.id).m4a"
        return documentsDirectory().appendingPathComponent(fileName)
    }

    private func documentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private func loadPhrases() {
        guard let url = Bundle.main.url(forResource: "Phrases", withExtension: "json") else {
            phrases = Phrase.fallback
            return
        }

        do {
            let data = try Data(contentsOf: url)
            phrases = try JSONDecoder().decode([Phrase].self, from: data)
        } catch {
            phrases = Phrase.fallback
        }
    }
}
