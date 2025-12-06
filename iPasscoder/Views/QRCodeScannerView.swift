//
//  QRCodeScannerView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/23/25.
//

import SwiftUI
import AVFoundation

// MARK: - Improved Scanner Overlay
struct ScannerOverlayView: View {
    @Binding var torchIsOn: Bool
    @State private var isAnimating = false

    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.7)

            // Scanning reticle and animation
            ZStack {
                // Main frame
                RoundedRectangle(cornerRadius: 25, style: .continuous)
                    .stroke(Color.white, lineWidth: 3)
                    .frame(width: 280, height: 280)
                
                // Corner brackets for a more "scanner-like" feel
                Path { path in
                    // Top Left
                    path.move(to: CGPoint(x: 20, y: 0))
                    path.addLine(to: CGPoint(x: 0, y: 0))
                    path.addLine(to: CGPoint(x: 0, y: 20))
                    // Top Right
                    path.move(to: CGPoint(x: 260, y: 0))
                    path.addLine(to: CGPoint(x: 280, y: 0))
                    path.addLine(to: CGPoint(x: 280, y: 20))
                    // Bottom Left
                    path.move(to: CGPoint(x: 0, y: 260))
                    path.addLine(to: CGPoint(x: 0, y: 280))
                    path.addLine(to: CGPoint(x: 20, y: 280))
                    // Bottom Right
                    path.move(to: CGPoint(x: 280, y: 260))
                    path.addLine(to: CGPoint(x: 280, y: 280))
                    path.addLine(to: CGPoint(x: 260, y: 280))
                }
                .stroke(Color.accentGold, lineWidth: 6)
                .frame(width: 280, height: 280)


                // Animated scanning line
                Rectangle()
                    .fill(Color.accentGold)
                    .frame(height: 2)
                    .shadow(color: .accentGold, radius: 4, y: 0)
                    .offset(y: isAnimating ? 140 : -140)
                    .animation(Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isAnimating)

            }
            .onAppear {
                isAnimating = true
            }
            
            // UI elements outside the cutout area
            VStack {
                Spacer()
                Text("Position QR code within the frame")
                    .foregroundColor(.white)
                    .font(.subheadline)
                    .padding(.bottom, 32)
                
                // Torch button for low-light conditions
                Button(action: { torchIsOn.toggle() }) {
                    Image(systemName: torchIsOn ? "bolt.fill" : "bolt.slash.fill")
                        .font(.title)
                        .padding()
                        .background(Color.black.opacity(0.5))
                        .clipShape(Circle())
                }
                .foregroundColor(torchIsOn ? .yellow : .white)
                .padding(.bottom, 40)
            }
            .padding(.top, 320)
        }
        .edgesIgnoringSafeArea(.all)
    }
}


struct QRCodeScannerView: UIViewControllerRepresentable {
    @Environment(\.presentationMode) var presentationMode
    
    // Coordinator class to manage the AVFoundation session and delegate callbacks
    class Coordinator: NSObject, AVCaptureMetadataOutputObjectsDelegate {
        var parent: QRCodeScannerView
        var session = AVCaptureSession()
        private var hasScanned = false

        init(parent: QRCodeScannerView) {
            self.parent = parent
        }

        func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
            if hasScanned { return }
            
            if let metadataObject = metadataObjects.first,
               let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject,
               let stringValue = readableObject.stringValue,
               stringValue.starts(with: "otpauth://") {
                
                // CORRECTED: Called the right haptic feedback generator and type
                FeedbackManager.shared.generateNotificationHaptic(type: .success)
                parent.didFindCode(stringValue)
                hasScanned = true
                
                // Stop the session and dismiss the view after a successful scan
                session.stopRunning()
                DispatchQueue.main.async {
                    self.parent.presentationMode.wrappedValue.dismiss()
                }
            }
        }
        
        // Function to toggle the torch
        func toggleTorch(on: Bool) {
            guard let device = AVCaptureDevice.default(for: .video), device.hasTorch else { return }
            do {
                try device.lockForConfiguration()
                device.torchMode = on ? .on : .off
                device.unlockForConfiguration()
            } catch {
                print("Torch could not be used")
            }
        }
    }

    var didFindCode: (String) -> Void
    @State private var torchIsOn: Bool = false

    func makeUIViewController(context: Context) -> UIViewController {
        let viewController = UIViewController()
        
        // 1. Check for camera permissions
        switch AVCaptureDevice.authorizationStatus(for: .video) {
            case .authorized: // The user has previously granted access to the camera.
                setupCamera(for: viewController, context: context)
            case .notDetermined: // The user has not yet been asked for camera access.
                AVCaptureDevice.requestAccess(for: .video) { granted in
                    DispatchQueue.main.async {
                        if granted {
                            self.setupCamera(for: viewController, context: context)
                        } else {
                            // User denied access, dismiss the view
                            self.presentationMode.wrappedValue.dismiss()
                        }
                    }
                }
            case .denied, .restricted: // The user has previously denied access.
                // You can show an alert here to guide the user to settings
                self.presentationMode.wrappedValue.dismiss()
            @unknown default:
                fatalError()
        }
        
        return viewController
    }

    private func setupCamera(for viewController: UIViewController, context: Context) {
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else {
            // Handle case where camera is not available
            return
        }
        
        let videoInput: AVCaptureDeviceInput
        do {
            videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        } catch {
            return
        }

        if (context.coordinator.session.canAddInput(videoInput)) {
            context.coordinator.session.addInput(videoInput)
        } else {
            return
        }

        let metadataOutput = AVCaptureMetadataOutput()
        if (context.coordinator.session.canAddOutput(metadataOutput)) {
            context.coordinator.session.addOutput(metadataOutput)
            metadataOutput.setMetadataObjectsDelegate(context.coordinator, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.qr]
        } else {
            return
        }
        
        let previewLayer = AVCaptureVideoPreviewLayer(session: context.coordinator.session)
        previewLayer.frame = viewController.view.layer.bounds
        previewLayer.videoGravity = .resizeAspectFill
        viewController.view.layer.addSublayer(previewLayer)
        
        // Add the SwiftUI overlay
        let overlayView = ScannerOverlayView(torchIsOn: $torchIsOn)
        let hostingController = UIHostingController(rootView: overlayView)
        hostingController.view.backgroundColor = .clear
        
        viewController.addChild(hostingController)
        viewController.view.addSubview(hostingController.view)
        hostingController.didMove(toParent: viewController)
        
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: viewController.view.topAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: viewController.view.bottomAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: viewController.view.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: viewController.view.trailingAnchor)
        ])
        
        DispatchQueue.global(qos: .userInitiated).async {
             context.coordinator.session.startRunning()
        }
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        // Toggle the torch when the state changes
        context.coordinator.toggleTorch(on: torchIsOn)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
}
