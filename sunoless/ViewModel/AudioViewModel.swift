import SwiftUI
internal import Combine
import UniformTypeIdentifiers

final class AudioViewModel: ObservableObject {

    @Published var files: [AudioFile] = []
    @Published var isProcessing = false

    let processor = AudioProcessor()

    func pickFiles() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.allowedContentTypes = [UTType.audio]

        if panel.runModal() == .OK {
            files = panel.urls.map { AudioFile(url: $0) }
        }
    }

    func processFiles() {
        isProcessing = true

        DispatchQueue.global(qos: .userInitiated).async {

            for i in self.files.indices {

                let input = self.files[i].url
                let output = self.processor.render(input: input)

                DispatchQueue.main.async {
                    self.files[i].processedURL = output
                }
            }

            DispatchQueue.main.async {
                self.isProcessing = false
            }
        }
    }
}
