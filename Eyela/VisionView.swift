//
//  VisionView.swift
//  Eyela
//
//  Created by Reema Jamjoom on 17/03/2025.
//
import SwiftUI
import AVFoundation

struct VisionView: View {
    @StateObject private var cameraManager = CameraManager()

    var body: some View {
        ZStack {
            CameraPreviewView(cameraManager: cameraManager)
                .edgesIgnoringSafeArea(.all)

            //  Use cameraManager.detectedObjects directly
            ForEach(cameraManager.detectedObjects) { object in
                BoundingBoxView(object: object)
            }
        }
        .onAppear {
            cameraManager.checkCameraPermissionAndSetup()
        }
    }
}

// MARK: - Camera Preview Wrapper
struct CameraPreviewView: UIViewRepresentable {
    @ObservedObject var cameraManager: CameraManager
    
    func makeUIView(context: Context) -> CameraPreviewUIView {
        let view = CameraPreviewUIView()
        view.previewLayer = cameraManager.previewLayer
        return view
    }
    
    func updateUIView(_ uiView: CameraPreviewUIView, context: Context) {
        uiView.previewLayer = cameraManager.previewLayer
    }
}

// MARK: - Custom UIView for Preview Layer
class CameraPreviewUIView: UIView {
    var previewLayer: AVCaptureVideoPreviewLayer? {
        didSet {
            if let previewLayer = previewLayer {
                previewLayer.frame = bounds
                previewLayer.videoGravity = .resizeAspectFill
                layer.sublayers?.forEach { $0.removeFromSuperlayer() }
                layer.addSublayer(previewLayer)
            }
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer?.frame = bounds
    }
}

// MARK: - Bounding Box View
struct BoundingBoxView: View {
    let object: DetectedObject
    
    var body: some View {
        Rectangle()
            .stroke(Color.green, lineWidth: 2)
            .frame(width: object.boundingBox.width,
                   height: object.boundingBox.height)
            .position(x: object.boundingBox.midX,
                      y: object.boundingBox.midY)
            .overlay(
                Text("\(object.label) (\(Int(object.confidence * 100))%)")
                    .padding(4)
                    .background(Color.green.opacity(0.5))
                    .foregroundColor(.white)
                    .font(.caption)
            )
    }
}
