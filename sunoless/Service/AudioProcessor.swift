import AVFoundation

final class AudioProcessor {

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()

    private let eq = AVAudioUnitEQ(numberOfBands: 3)
    private let distortion = AVAudioUnitDistortion()

    init() {
        setupFX()
    }

    private func setupFX() {

        engine.attach(player)
        engine.attach(eq)
        engine.attach(distortion)

        // EQ
        let low = eq.bands[0]
        low.filterType = .highPass
        low.frequency = 30
        low.bypass = false

        let mid = eq.bands[1]
        mid.filterType = .parametric
        mid.frequency = 300
        mid.gain = -3
        mid.bandwidth = 1.0
        mid.bypass = false

        let high = eq.bands[2]
        high.filterType = .lowPass
        high.frequency = 17000
        high.bypass = false

        // Distortion
        distortion.loadFactoryPreset(.multiDistortedCubed)
        distortion.preGain = -6
        distortion.wetDryMix = 10
    }

    func render(input: URL) -> URL? {

        let outputURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString + ".wav")

        do {
            let file = try AVAudioFile(forReading: input)
            let format = file.processingFormat

            // ❗ RESET EVERYTHING FIRST
            engine.stop()
            engine.reset()

            player.stop()
            player.reset()

            // REBUILD GRAPH (IMPORTANT)
            engine.attach(player)
            engine.attach(eq)
            engine.attach(distortion)

            engine.connect(player, to: eq, format: format)
            engine.connect(eq, to: distortion, format: format)
            engine.connect(distortion, to: engine.mainMixerNode, format: format)

            // ❗ MUST BE AFTER CONNECTIONS
            try engine.enableManualRenderingMode(
                .offline,
                format: format,
                maximumFrameCount: 4096
            )

            try engine.start()

            // Schedule file AFTER engine start
            player.scheduleFile(file, at: nil)
            player.play()

            let outputFile = try AVAudioFile(
                forWriting: outputURL,
                settings: format.settings
            )

            let buffer = AVAudioPCMBuffer(
                pcmFormat: engine.manualRenderingFormat,
                frameCapacity: 4096
            )!

            while engine.manualRenderingSampleTime < file.length {

                let framesToRender = min(
                    buffer.frameCapacity,
                    AVAudioFrameCount(file.length - engine.manualRenderingSampleTime)
                )

                let status = try engine.renderOffline(framesToRender, to: buffer)

                switch status {

                case .success:
                    try outputFile.write(from: buffer)

                case .cannotDoInCurrentContext:
                    continue

                case .insufficientDataFromInputNode:
                    break

                case .error:
                    print("❌ Render error")
                    return nil

                @unknown default:
                    return nil
                }
            }

            engine.stop()
            engine.disableManualRenderingMode()

            print("✅ Render OK:", outputURL.path)
            return outputURL

        } catch {
            print("❌ Render failed:", error)
            return nil
        }
    }
}
