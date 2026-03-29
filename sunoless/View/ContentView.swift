import SwiftUI

struct ContentView: View {

    @StateObject var vm = AudioViewModel()
    private let player = AudioPlayer()

    var body: some View {
        VStack(spacing: 20) {

            Text("Audio Processor")
                .font(.largeTitle)

            HStack {
                Button("Load Audio") {
                    vm.pickFiles()
                }

                Button("Process") {
                    vm.processFiles()
                }
                .disabled(vm.files.isEmpty)
            }
           
            if vm.isProcessing {
                ProgressView("Processing...")
            }

            List(vm.files) { file in
                VStack(alignment: .leading) {

                    Text(file.url.lastPathComponent)

                    if let processed = file.processedURL {
                        HStack {
                            Text("✅ Processed")
                            Button("Reveal File") {
                                NSWorkspace.shared.selectFile(
                                    processed.path,
                                    inFileViewerRootedAtPath: processed.deletingLastPathComponent().path
                                )
                            }
                            Button("Play") {
                                player.play(url: processed)
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .frame(width: 500, height: 400)
    }
}
#Preview {
    ContentView()
}
