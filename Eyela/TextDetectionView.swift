//
//  TextDetectionView.swift
//  Eyela
//
//  Created by Reema Jamjoom on 12/05/2025.
//
import SwiftUI
import AVFoundation
import Vision

// MARK: - Main View
struct TextDetectionView: View {
    @StateObject private var camera = CameraModel()
    @StateObject private var imageOCR = OCR()
    @State private var showCamera = true
    @State private var languageCorrection = true
    @State private var selectedLanguage = "en-US"
    @State private var selectedRecognitionLevel = "Accurate"

    var body: some View {
        VStack {
            Text("Text Detection")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(Color("BackgroundColor2"))

            ZStack {
                Rectangle()
                    .fill(Color.black.opacity(0.1))
                    .edgesIgnoringSafeArea(.all) // This will make the rectangle fill the entire screen
                    .cornerRadius(20)

                if showCamera {
                    CameraPreview(camera: camera)
                        .edgesIgnoringSafeArea(.all)  // Make sure the camera preview fills the entire space
                        .cornerRadius(20)
                        .task {
                            if await camera.checkCameraAuthorization() {
                                camera.setup()
                            } else {
                                showCamera = false
                            }
                        }
                }
            }

            Button(action: {
                camera.capturePhoto { imageData in
                    Task {
                        try await imageOCR.performOCR(imageData: imageData)
                    }
                }
            }) {
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color("BackgroundColor2"))
                    .frame(width: 300, height: 70)
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(Color.black, lineWidth: 1)
                    )
                    .overlay(
                        Text("Take Photo")
                            .foregroundColor(.white)
                            .font(.headline)
                    )
            }
            .padding(.bottom, 10)

            VStack(alignment: .leading) {
                Text("Extracted Text:")
                    .font(.headline)
                    .foregroundColor(Color.black)

                ScrollView {
                    VStack(alignment: .leading, spacing: 5) {
                        ForEach(imageOCR.observations, id: \.self) { observation in
                            Text(observation.topCandidates(1).first?.string ?? "No text recognized")
                                .textSelection(.enabled)
                                .foregroundColor(.gray)
                        }
                    }
                }
                .frame(height: 120) // You can adjust the height as needed
            }
            .padding()
            .frame(width: 320)
            .background(Color.white)
            .cornerRadius(10)
            .shadow(radius: 2)
        }
        .padding()
        .background(Color.white)
        .onChange(of: selectedLanguage) {
            imageOCR.updateSettings(
                language: selectedLanguage,
                recognitionLevel: selectedRecognitionLevel,
                languageCorrection: languageCorrection
            )
        }
        .onChange(of: selectedRecognitionLevel) {
            imageOCR.updateSettings(
                language: selectedLanguage,
                recognitionLevel: selectedRecognitionLevel,
                languageCorrection: languageCorrection
            )
        }
    }
}

// MARK: - OCR Model
class OCR: ObservableObject {
    @Published var observations = [VNRecognizedTextObservation]()
    private var request: VNRecognizeTextRequest!
    private let synthesizer = AVSpeechSynthesizer()
    init() {
        request = VNRecognizeTextRequest { [weak self] request, error in
            DispatchQueue.main.async {
                guard let self = self,
                      let results = request.results as? [VNRecognizedTextObservation]
                else { return }

                self.observations = results
                self.speakRecognizedText()  // 👈 read aloud immediately after OCR
            }
        }
    }
    func speakRecognizedText() {
         
        synthesizer.stopSpeaking(at: .immediate) // ensure old speech is cancelled

            let text = observations
                .compactMap { $0.topCandidates(1).first?.string }
                .joined(separator: " ")

            guard !text.isEmpty else { return }

            let utterance = AVSpeechUtterance(string: text)
            utterance.voice = AVSpeechSynthesisVoice(language: "en-US") // or use selectedLanguage
            synthesizer.speak(utterance)
        }
      
    
    func updateSettings(language: String, recognitionLevel: String, languageCorrection: Bool) {
        objectWillChange.send()
        request.usesLanguageCorrection = languageCorrection
        request.recognitionLanguages = [language]
        request.recognitionLevel = recognitionLevel == "Fast" ? .fast : .accurate
    }

    func performOCR(imageData: Data) async throws {
        observations.removeAll()
        let handler = VNImageRequestHandler(data: imageData, options: [:])
        
        try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try handler.perform([self.request])
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}

// MARK: - Camera Model
class CameraModel: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
    @Published var session = AVCaptureSession()
    private var output = AVCapturePhotoOutput()
    private var previewLayer = AVCaptureVideoPreviewLayer()
    private var photoCaptureCompletion: ((Data) -> Void)?

    func checkCameraAuthorization() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return true
        case .notDetermined:
            return await withCheckedContinuation { continuation in
                AVCaptureDevice.requestAccess(for: .video) { granted in
                    continuation.resume(returning: granted)
                }
            }
        default:
            return false
        }
    }

    func setup() {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else { return }
        
        do {
            let input = try AVCaptureDeviceInput(device: device)
            if session.canAddInput(input) && session.canAddOutput(output) {
                session.beginConfiguration()
                session.addInput(input)
                session.addOutput(output)
                session.commitConfiguration()
                session.startRunning()
            }
        } catch {
            print("Error setting up camera: \(error)")
        }
    }

    func capturePhoto(completion: @escaping (Data) -> Void) {
        let settings = AVCapturePhotoSettings()
        self.photoCaptureCompletion = completion
        output.capturePhoto(with: settings, delegate: self)
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let imageData = photo.fileDataRepresentation() else { return }
        photoCaptureCompletion?(imageData)
    }
}

/// MARK: - Camera Preview
struct CameraPreview: UIViewRepresentable {
    @ObservedObject var camera: CameraModel

    /// A UIView whose backing layer _is_ AVCaptureVideoPreviewLayer
    class VideoPreviewView: UIView {
        override class var layerClass: AnyClass {
            AVCaptureVideoPreviewLayer.self
        }
        var previewLayer: AVCaptureVideoPreviewLayer {
            layer as! AVCaptureVideoPreviewLayer
        }
    }

    func makeUIView(context: Context) -> VideoPreviewView {
        let view = VideoPreviewView()
        view.previewLayer.session = camera.session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: VideoPreviewView, context: Context) {
        // keep the previewLayer exactly the size of its UIView container
        uiView.previewLayer.frame = uiView.bounds
    }
}

// MARK: - Preview
struct TextDetectionView_Previews: PreviewProvider {
    static var previews: some View {
        TextDetectionView()
    }
}
