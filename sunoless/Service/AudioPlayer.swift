import AVFoundation

final class AudioPlayer {

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()

    init() {
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: nil)

        try? engine.start()
    }

    func play(url: URL) {
        do {
            player.stop()

            let file = try AVAudioFile(forReading: url)

            player.scheduleFile(file, at: nil)
            player.play()

        } catch {
            print("❌ Play error:", error)
        }
    }

    func stop() {
        player.stop()
    }
}
