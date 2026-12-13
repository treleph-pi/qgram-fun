import Foundation
import Vision

guard CommandLine.arguments.count == 2 else {
    fatalError("Usage: verify-login-screen.swift <simulator-screenshot>")
}
let url = URL(fileURLWithPath: CommandLine.arguments[1])
let request = VNRecognizeTextRequest()
request.recognitionLevel = .accurate
try VNImageRequestHandler(url: url).perform([request])
let text = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n").lowercased()
guard text.contains("qgram"), text.contains("email") else {
    fatalError("Login screen OCR did not find QGram branding and email sign-in: \(text)")
}
print("QGram email login screen verified by simulator OCR")
