//
//  ObjectDetector.swift
//  Eyela
//
//  Created by Reema Jamjoom on 17/03/2025.
//
import Vision
import UIKit

extension NSNotification.Name {
    static let detectedObjectsUpdated = NSNotification.Name("detectedObjectsUpdated")
}

class ObjectDetector {
    private var requests = [VNRequest]()
    
    // MARK: - Cooldown Configuration
    private var lastSpokenTimestamps: [String: Date] = [:]
    private let speechCooldown: TimeInterval = 5 // Cooldown in seconds

    init() {
        setupVision()
    }

    private func setupVision() {
        guard let modelURL = Bundle.main.url(forResource: "YOLOv3", withExtension: "mlmodelc") else {
            print(" Model file not found!")
            return
        }

        do {
            let visionModel = try VNCoreMLModel(for: MLModel(contentsOf: modelURL))
            let objectRecognition = VNCoreMLRequest(model: visionModel) { request, error in
                guard let results = request.results as? [VNRecognizedObjectObservation] else {
                    print(" No objects detected!")
                    return
                }

                print(" Detected \(results.count) objects")
                self.processResults(results)
            }
            objectRecognition.imageCropAndScaleOption = .scaleFill
            requests = [objectRecognition]
            print(" Vision model successfully loaded!")
        } catch {
            print(" Vision setup error: \(error.localizedDescription)")
        }
    }

    func detectObjects(in pixelBuffer: CVPixelBuffer) {
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])

        do {
            try handler.perform(requests)
        } catch {
            print(" Detection error: \(error.localizedDescription)")
        }
    }

    private func processResults(_ results: [VNRecognizedObjectObservation]) {
        let now = Date()
        var detectedObjects: [DetectedObject] = []

        for observation in results {
            guard let label = observation.labels.first?.identifier else { continue }

            // Filter out objects recently spoken
            if let lastSpoken = lastSpokenTimestamps[label], now.timeIntervalSince(lastSpoken) < speechCooldown {
                continue
            }

            lastSpokenTimestamps[label] = now

            let confidence = observation.confidence
            let boundingBox = convertBoundingBox(observation.boundingBox)
            print(" Object: \(label) (\(Int(confidence * 100))%) at \(boundingBox)")

            detectedObjects.append(DetectedObject(label: label, confidence: confidence, boundingBox: boundingBox))
        }

        if !detectedObjects.isEmpty {
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: .detectedObjectsUpdated, object: detectedObjects)
            }
        }
    }

    private func convertBoundingBox(_ rect: CGRect) -> CGRect {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height

        let newX = rect.origin.x * screenWidth
        let newY = (1 - rect.origin.y - rect.height) * screenHeight
        let newWidth = rect.width * screenWidth
        let newHeight = rect.height * screenHeight

        return CGRect(x: newX, y: newY, width: newWidth, height: newHeight)
    }
}

struct DetectedObject: Identifiable {
    let id = UUID()
    let label: String
    let confidence: Float
    let boundingBox: CGRect
}
