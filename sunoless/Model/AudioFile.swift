import Foundation

struct AudioFile: Identifiable {
    let id = UUID()
    let url: URL
    var processedURL: URL?
}
