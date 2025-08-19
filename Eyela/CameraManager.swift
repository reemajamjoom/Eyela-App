//
//  CameraManager.swift
//  Eyela
//
//  Created by Reema Jamjoom on 17/03/2025.
//
import AVFoundation
import Combine

class CameraManager: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
   @Published var previewLayer: AVCaptureVideoPreviewLayer?
   @Published var detectedObjects: [DetectedObject] = []

   private let session = AVCaptureSession()
   private let videoOutput = AVCaptureVideoDataOutput()
   private let queue = DispatchQueue(label: "camera-queue")
   private let objectDetector = ObjectDetector()
   private let speechSynthesizer = AVSpeechSynthesizer()

   override init() {
       super.init()
       checkCameraPermissionAndSetup()
       setupNotificationListener()
   }
   
   private func setupNotificationListener() {
       NotificationCenter.default.addObserver(self, selector: #selector(updateDetectedObjects(_:)), name: .detectedObjectsUpdated, object: nil)
   }
   
   @objc private func updateDetectedObjects(_ notification: Notification) {
       if let objects = notification.object as? [DetectedObject] {
           DispatchQueue.main.async {
               self.detectedObjects = objects
               print(" Updated detected objects: \(self.detectedObjects.count)")
               self.speakDetectedObjects(objects) //  Announce detected objects
           }
       }
   }

   private func speakDetectedObjects(_ objects: [DetectedObject]) {
       guard !objects.isEmpty else { return }

       let detectedText = objects.map { object in
           return "\(object.label), \(Int(object.confidence * 100)) percent confidence"
       }.joined(separator: ". ")

       let speechText = "Detected \(objects.count) objects. \(detectedText)."
       let utterance = AVSpeechUtterance(string: speechText)
       utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
       utterance.rate = 0.5

       DispatchQueue.main.async {
           self.speechSynthesizer.speak(utterance)
       }
   }

   func checkCameraPermissionAndSetup() {
       let authorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
       
       switch authorizationStatus {
       case .notDetermined:
           AVCaptureDevice.requestAccess(for: .video) { granted in
               if granted {
                   DispatchQueue.main.async {
                       self.setupCamera()
                   }
               } else {
                   print(" Camera access denied")
               }
           }
       case .authorized:
           setupCamera()
       case .denied, .restricted:
           print(" Camera access denied. Ask user to enable in Settings.")
       @unknown default:
           print(" Unknown camera permission state.")
       }
   }

   private func setupCamera() {
       queue.async {
           guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
               print(" No camera found")
               return
           }
           
           do {
               let input = try AVCaptureDeviceInput(device: device)
               
               self.session.beginConfiguration()
               self.session.inputs.forEach { self.session.removeInput($0) }
               
               if self.session.canAddInput(input) {
                   self.session.addInput(input)
               } else {
                   print(" Could not add camera input")
                   self.session.commitConfiguration()
                   return
               }
               
               if self.session.canAddOutput(self.videoOutput) {
                   self.session.addOutput(self.videoOutput)
                   
                   self.videoOutput.alwaysDiscardsLateVideoFrames = true
                   self.videoOutput.videoSettings = [
                       kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_420YpCbCr8BiPlanarFullRange)
                   ]
                   
                   self.videoOutput.setSampleBufferDelegate(self, queue: self.queue)
               } else {
                   print(" Could not add video data output to the session")
                   self.session.commitConfiguration()
                   return
               }

               self.session.commitConfiguration()
               
               DispatchQueue.main.async {
                   let previewLayer = AVCaptureVideoPreviewLayer(session: self.session)
                   previewLayer.videoGravity = .resizeAspectFill
                   self.previewLayer = previewLayer
               }

               self.session.startRunning()
               
               DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                   print(" Session running: \(self.session.isRunning)")
               }
               
           } catch {
               print(" Camera setup error: \(error.localizedDescription)")
           }
       }
   }

   func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
       guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
       objectDetector.detectObjects(in: pixelBuffer)
   }
}
