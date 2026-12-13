import AVFoundation
import Foundation

/// Procedural 8-bit retro chiptune sound synthesizer (zero external audio files needed).
final class ChiptuneSoundEngine: @unchecked Sendable {
    static let shared = ChiptuneSoundEngine()

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let format: AVAudioFormat
    private var isStarted = false
    var isEnabled: Bool = true

    private init() {
        format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.28
    }

    private func ensureStarted() {
        guard !isStarted else { return }
        do {
            try engine.start()
            player.play()
            isStarted = true
        } catch {
            // Audio device unavailable; fail gracefully
        }
    }

    enum Waveform {
        case square
        case triangle
        case noise
    }

    struct Note {
        let freq: Double
        let duration: Double
        let waveform: Waveform
        let volume: Float
    }

    private func playSequence(_ notes: [Note]) {
        guard isEnabled else { return }
        ensureStarted()
        guard isStarted else { return }

        let sampleRate = format.sampleRate
        let totalSamples = notes.reduce(0) { $0 + Int($1.duration * sampleRate) }
        guard totalSamples > 0,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(totalSamples)) else {
            return
        }
        buffer.frameLength = AVAudioFrameCount(totalSamples)
        guard let samples = buffer.floatChannelData?[0] else { return }

        var cursor = 0
        for note in notes {
            let count = Int(note.duration * sampleRate)
            for i in 0..<count {
                let t = Double(i) / sampleRate
                let progress = Double(i) / Double(max(1, count))
                let env: Float
                if progress < 0.05 {
                    env = Float(progress / 0.05)
                } else if progress > 0.78 {
                    env = Float((1.0 - progress) / 0.22)
                } else {
                    env = 1.0
                }

                let raw: Float
                if note.freq <= 1.0 {
                    raw = 0.0
                } else {
                    switch note.waveform {
                    case .square:
                        let phase = sin(2.0 * Double.pi * note.freq * t)
                        raw = phase >= 0 ? 0.8 : -0.8
                    case .triangle:
                        let period = 1.0 / note.freq
                        let p = (t.truncatingRemainder(dividingBy: period)) / period
                        raw = Float(4.0 * abs(p - 0.5) - 1.0)
                    case .noise:
                        raw = Float.random(in: -0.7...0.7)
                    }
                }
                samples[cursor + i] = raw * env * note.volume
            }
            cursor += count
        }

        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
    }

    func playButtonA() {
        playSequence([Note(freq: 880, duration: 0.045, waveform: .square, volume: 0.35)])
    }

    func playButtonB() {
        playSequence([
            Note(freq: 1046, duration: 0.04, waveform: .square, volume: 0.38),
            Note(freq: 1318, duration: 0.055, waveform: .square, volume: 0.35)
        ])
    }

    func playButtonC() {
        playSequence([
            Note(freq: 660, duration: 0.04, waveform: .square, volume: 0.32),
            Note(freq: 440, duration: 0.05, waveform: .square, volume: 0.28)
        ])
    }

    func playEat() {
        playSequence([
            Note(freq: 523, duration: 0.06, waveform: .square, volume: 0.35),
            Note(freq: 659, duration: 0.06, waveform: .square, volume: 0.35),
            Note(freq: 784, duration: 0.08, waveform: .square, volume: 0.38)
        ])
    }

    func playHappy() {
        playSequence([
            Note(freq: 784, duration: 0.07, waveform: .triangle, volume: 0.45),
            Note(freq: 988, duration: 0.07, waveform: .triangle, volume: 0.45),
            Note(freq: 1175, duration: 0.11, waveform: .square, volume: 0.35)
        ])
    }

    func playClean() {
        playSequence([
            Note(freq: 600, duration: 0.05, waveform: .triangle, volume: 0.4),
            Note(freq: 900, duration: 0.05, waveform: .triangle, volume: 0.4),
            Note(freq: 1200, duration: 0.09, waveform: .square, volume: 0.35)
        ])
    }

    func playError() {
        playSequence([
            Note(freq: 220, duration: 0.09, waveform: .square, volume: 0.35),
            Note(freq: 165, duration: 0.12, waveform: .square, volume: 0.35)
        ])
    }

    func playHit() {
        playSequence([
            Note(freq: 180, duration: 0.045, waveform: .noise, volume: 0.5),
            Note(freq: 120, duration: 0.065, waveform: .square, volume: 0.4)
        ])
    }

    func playPerfectBlock() {
        playSequence([
            Note(freq: 1175, duration: 0.05, waveform: .square, volume: 0.4),
            Note(freq: 1568, duration: 0.08, waveform: .square, volume: 0.42),
            Note(freq: 2093, duration: 0.09, waveform: .triangle, volume: 0.45)
        ])
    }

    func playSpecial() {
        playSequence([
            Note(freq: 440, duration: 0.05, waveform: .square, volume: 0.4),
            Note(freq: 660, duration: 0.05, waveform: .square, volume: 0.42),
            Note(freq: 880, duration: 0.06, waveform: .square, volume: 0.45),
            Note(freq: 1320, duration: 0.08, waveform: .square, volume: 0.48),
            Note(freq: 240, duration: 0.14, waveform: .noise, volume: 0.55)
        ])
    }

    func playLevelUp() {
        playSequence([
            Note(freq: 523, duration: 0.07, waveform: .square, volume: 0.38),
            Note(freq: 659, duration: 0.07, waveform: .square, volume: 0.38),
            Note(freq: 784, duration: 0.07, waveform: .square, volume: 0.40),
            Note(freq: 1046, duration: 0.18, waveform: .square, volume: 0.44)
        ])
    }

    func playEvolution() {
        playSequence([
            Note(freq: 440, duration: 0.08, waveform: .square, volume: 0.38),
            Note(freq: 554, duration: 0.08, waveform: .square, volume: 0.38),
            Note(freq: 659, duration: 0.08, waveform: .square, volume: 0.40),
            Note(freq: 880, duration: 0.10, waveform: .square, volume: 0.42),
            Note(freq: 1108, duration: 0.10, waveform: .square, volume: 0.44),
            Note(freq: 1318, duration: 0.25, waveform: .square, volume: 0.48)
        ])
    }

    func playVictory() {
        playSequence([
            Note(freq: 523, duration: 0.08, waveform: .square, volume: 0.38),
            Note(freq: 659, duration: 0.08, waveform: .square, volume: 0.38),
            Note(freq: 784, duration: 0.08, waveform: .square, volume: 0.38),
            Note(freq: 659, duration: 0.07, waveform: .square, volume: 0.36),
            Note(freq: 1046, duration: 0.22, waveform: .square, volume: 0.45)
        ])
    }
}
