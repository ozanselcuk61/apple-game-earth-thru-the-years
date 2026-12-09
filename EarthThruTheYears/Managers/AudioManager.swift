import SpriteKit
import AVFoundation

class AudioManager {
    static let shared = AudioManager()

    private var cachedWaveData: [String: Data] = [:]
    private var activePlayers: [AVAudioPlayer] = []

    private init() {
        configureAudioSession()
        preloadSounds()
    }

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // Audio session failure should never break gameplay
        }
    }

    private func preloadSounds() {
        cachedWaveData["coin"] = synthesizeTone(frequencies: [987.77, 1318.51], durations: [0.055, 0.11], volume: 0.25)
        cachedWaveData["jump"] = synthesizeSweep(startFreq: 260, endFreq: 620, duration: 0.13, volume: 0.22)
        cachedWaveData["hurt"] = synthesizeSweep(startFreq: 300, endFreq: 110, duration: 0.22, volume: 0.30)
        cachedWaveData["defeat"] = synthesizeSweep(startFreq: 480, endFreq: 220, duration: 0.14, volume: 0.25)
        cachedWaveData["powerup"] = synthesizeTone(frequencies: [523.25, 659.25, 783.99, 1046.5], durations: [0.06, 0.06, 0.06, 0.14], volume: 0.24)
        cachedWaveData["laser"] = synthesizeSweep(startFreq: 1100, endFreq: 320, duration: 0.12, volume: 0.20)
        cachedWaveData["levelComplete"] = synthesizeTone(frequencies: [523.25, 659.25, 783.99, 1046.5], durations: [0.1, 0.1, 0.1, 0.28], volume: 0.26)
        cachedWaveData["gameOver"] = synthesizeTone(frequencies: [392.0, 349.23, 329.63, 261.63], durations: [0.14, 0.14, 0.14, 0.32], volume: 0.26)
        cachedWaveData["button"] = synthesizeTone(frequencies: [660.0], durations: [0.045], volume: 0.18)
        cachedWaveData["amber"] = synthesizeTone(frequencies: [1174.66, 1567.98, 2093.0], durations: [0.055, 0.055, 0.14], volume: 0.24)
        cachedWaveData["chest"] = synthesizeTone(frequencies: [523.25, 659.25, 783.99, 1046.5, 1318.51], durations: [0.05, 0.05, 0.05, 0.07, 0.20], volume: 0.27)
    }

    private func play(_ key: String) {
        guard SaveManager.shared.soundEnabled, let data = cachedWaveData[key] else { return }

        // Prune finished players to keep memory bounded
        activePlayers.removeAll { !$0.isPlaying }
        if activePlayers.count >= 8 {
            activePlayers.removeFirst()
        }

        do {
            let player = try AVAudioPlayer(data: data)
            player.prepareToPlay()
            player.play()
            activePlayers.append(player)
        } catch {
            // Ignore playback failure
        }
    }

    func playCoinSound(on node: SKNode) {
        play("coin")
    }

    func playAmberSound(on node: SKNode) {
        play("amber")
    }

    func playChestSound(on node: SKNode) {
        play("chest")
    }

    func playJumpSound(on node: SKNode) {
        play("jump")
    }

    func playHurtSound(on node: SKNode) {
        play("hurt")
    }

    func playEnemyDefeatSound(on node: SKNode) {
        play("defeat")
    }

    func playPowerUpSound(on node: SKNode) {
        play("powerup")
    }

    func playLaserSound(on node: SKNode) {
        play("laser")
    }

    func playLevelCompleteSound(on node: SKNode) {
        play("levelComplete")
    }

    func playGameOverSound(on node: SKNode) {
        play("gameOver")
    }

    func playButtonSound(on node: SKNode) {
        play("button")
    }

    // MARK: - Retro PCM WAV Synthesis

    private func synthesizeTone(frequencies: [Double], durations: [Double], volume: Double) -> Data {
        let sampleRate = 22050
        var samples: [Int16] = []

        for (freq, dur) in zip(frequencies, durations) {
            let count = Int(Double(sampleRate) * dur)
            for i in 0..<count {
                let t = Double(i) / Double(sampleRate)
                let env = Swift.min(1.0, Double(count - i) / (Double(sampleRate) * 0.02))
                let wave = sin(2.0 * Double.pi * freq * t) >= 0 ? 1.0 : -1.0
                let sample = Int16(Swift.max(-32767.0, Swift.min(32767.0, wave * volume * env * 32767.0)))
                samples.append(sample)
            }
        }
        return makeWAVData(samples: samples, sampleRate: sampleRate)
    }

    private func synthesizeSweep(startFreq: Double, endFreq: Double, duration: Double, volume: Double) -> Data {
        let sampleRate = 22050
        let count = Int(Double(sampleRate) * duration)
        var samples: [Int16] = []
        samples.reserveCapacity(count)

        var phase = 0.0
        for i in 0..<count {
            let progress = Double(i) / Double(Swift.max(1, count - 1))
            let freq = startFreq + (endFreq - startFreq) * progress
            phase += 2.0 * Double.pi * freq / Double(sampleRate)
            let env = 1.0 - progress * 0.65
            let wave = sin(phase) >= 0 ? 1.0 : -1.0
            let sample = Int16(Swift.max(-32767.0, Swift.min(32767.0, wave * volume * env * 32767.0)))
            samples.append(sample)
        }
        return makeWAVData(samples: samples, sampleRate: sampleRate)
    }

    private func makeWAVData(samples: [Int16], sampleRate: Int) -> Data {
        let dataSize = UInt32(samples.count * 2)
        let chunkSize = UInt32(36) + dataSize
        var bytes: [UInt8] = []
        bytes.reserveCapacity(44 + samples.count * 2)

        func appendUInt32(_ value: UInt32) {
            bytes.append(UInt8(value & 0xFF))
            bytes.append(UInt8((value >> 8) & 0xFF))
            bytes.append(UInt8((value >> 16) & 0xFF))
            bytes.append(UInt8((value >> 24) & 0xFF))
        }
        func appendUInt16(_ value: UInt16) {
            bytes.append(UInt8(value & 0xFF))
            bytes.append(UInt8((value >> 8) & 0xFF))
        }

        bytes.append(contentsOf: [0x52, 0x49, 0x46, 0x46]) // "RIFF"
        appendUInt32(chunkSize)
        bytes.append(contentsOf: [0x57, 0x41, 0x56, 0x45]) // "WAVE"
        bytes.append(contentsOf: [0x66, 0x6D, 0x74, 0x20]) // "fmt "
        appendUInt32(16)                                   // PCM header size
        appendUInt16(1)                                    // PCM format
        appendUInt16(1)                                    // Mono
        appendUInt32(UInt32(sampleRate))
        appendUInt32(UInt32(sampleRate * 2))               // Byte rate
        appendUInt16(2)                                    // Block align
        appendUInt16(16)                                   // Bits per sample
        bytes.append(contentsOf: [0x64, 0x61, 0x74, 0x61]) // "data"
        appendUInt32(dataSize)

        for s in samples {
            appendUInt16(UInt16(bitPattern: s))
        }
        return Data(bytes)
    }
}
