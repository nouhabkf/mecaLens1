//
//  ScannerView.swift
//  mecaLens1
//
//  Created by mac01L04 on 12/11/2025.
//

import SwiftUI
import AVFoundation
import Vision

struct ScannerView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var cameraManager = CameraManager()
    @State private var capturedImage: UIImage?
    @State private var showResults = false
    @State private var isScanning = false
    @State private var scanResults: ScanResult?
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        ZStack {
            // Background gradient (même que les autres interfaces)
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.6)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.3), radius: 3)
                    }
                    
                    Spacer()
                    
                    Text("Scanner")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 2)
                    
                    Spacer()
                    
                    // Espace pour équilibrer
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.clear)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 15)
                
                // Vue caméra
                ZStack {
                    if let image = capturedImage {
                        // Afficher l'image capturée
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .clipped()
                    } else {
                        // Vue caméra en direct
                        CameraPreviewView(cameraManager: cameraManager)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .clipped()
                        
                        // Overlay avec zone de scan
                        VStack {
                            Spacer()
                            
                            // Zone de scan (rectangle au centre)
                            ZStack {
                                // Rectangle de scan
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.white, lineWidth: 3)
                                    .frame(width: 280, height: 280)
                                    .shadow(color: .black.opacity(0.5), radius: 10)
                                
                                // Coins animés
                                ScanCorners()
                                    .frame(width: 280, height: 280)
                                
                                // Instructions
                                VStack(spacing: 8) {
                                    Image(systemName: "viewfinder")
                                        .font(.system(size: 40))
                                        .foregroundColor(.white)
                                        .shadow(color: .black.opacity(0.5), radius: 5)
                                    
                                    Text("Positionnez la pièce dans le cadre")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.white)
                                        .shadow(color: .black.opacity(0.5), radius: 3)
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal, 20)
                                }
                                .offset(y: 160)
                            }
                            
                            Spacer()
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black)
                
                // Contrôles en bas
                VStack(spacing: 15) {
                    if capturedImage != nil {
                        // Boutons après capture
                        HStack(spacing: 20) {
                            // Bouton Refaire
                            Button {
                                withAnimation {
                                    capturedImage = nil
                                    scanResults = nil
                                    showResults = false
                                }
                            } label: {
                                VStack(spacing: 8) {
                                    Image(systemName: "arrow.clockwise")
                                        .font(.system(size: 24))
                                        .foregroundColor(.white)
                                    Text("Refaire")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.white)
                                }
                                .frame(width: 80, height: 80)
                                .background(Color.white.opacity(0.2))
                                .cornerRadius(20)
                            }
                            
                            Spacer()
                            
                            // Bouton Analyser
                            Button {
                                analyzeImage()
                            } label: {
                                VStack(spacing: 8) {
                                    if isScanning {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    } else {
                                        Image(systemName: "sparkles")
                                            .font(.system(size: 24))
                                            .foregroundColor(.white)
                                    }
                                    Text(isScanning ? "Analyse..." : "Analyser")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                .frame(width: 120, height: 80)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.blue.opacity(0.8), Color.purple.opacity(0.8)]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(20)
                                .shadow(color: .black.opacity(0.3), radius: 10)
                            }
                            .disabled(isScanning)
                            
                            Spacer()
                            
                            // Bouton Résultats
                            Button {
                                showResults = true
                            } label: {
                                VStack(spacing: 8) {
                                    Image(systemName: "list.bullet")
                                        .font(.system(size: 24))
                                        .foregroundColor(.white)
                                    Text("Résultats")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.white)
                                }
                                .frame(width: 80, height: 80)
                                .background(scanResults != nil ? Color.green.opacity(0.8) : Color.white.opacity(0.2))
                                .cornerRadius(20)
                            }
                            .disabled(scanResults == nil)
                        }
                        .padding(.horizontal, 30)
                    } else {
                        // Bouton de capture
                        HStack(spacing: 30) {
                            // Galerie
                            Button {
                                // Ouvrir la galerie
                                cameraManager.showImagePicker = true
                            } label: {
                                Image(systemName: "photo.on.rectangle")
                                    .font(.system(size: 24))
                                    .foregroundColor(.white)
                                    .frame(width: 60, height: 60)
                                    .background(Color.white.opacity(0.2))
                                    .cornerRadius(30)
                            }
                            
                            Spacer()
                            
                            // Bouton capture principal
                            Button {
                                capturePhoto()
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 80, height: 80)
                                        .shadow(color: .black.opacity(0.3), radius: 10)
                                    
                                    Circle()
                                        .stroke(Color.blue, lineWidth: 4)
                                        .frame(width: 70, height: 70)
                                }
                            }
                            
                            Spacer()
                            
                            // Flash
                            Button {
                                cameraManager.toggleFlash()
                            } label: {
                                Image(systemName: cameraManager.isFlashOn ? "bolt.fill" : "bolt.slash.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.white)
                                    .frame(width: 60, height: 60)
                                    .background(Color.white.opacity(0.2))
                                    .cornerRadius(30)
                            }
                        }
                        .padding(.horizontal, 40)
                    }
                }
                .padding(.vertical, 25)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.black.opacity(0.7), Color.black.opacity(0.9)]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
        }
        .onAppear {
            cameraManager.checkPermission()
        }
        .sheet(isPresented: $showResults) {
            if let results = scanResults {
                ScanResultsView(results: results)
            }
        }
        .alert("Erreur", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
        .sheet(isPresented: $cameraManager.showImagePicker) {
            ImagePicker(image: $capturedImage)
        }
    }
    
    private func capturePhoto() {
        cameraManager.capturePhoto { image in
            if let image = image {
                withAnimation {
                    capturedImage = image
                }
            }
        }
    }
    
    private func analyzeImage() {
        guard let image = capturedImage else { return }
        
        isScanning = true
        
        // Utiliser YOLO (modèle CoreML) pour analyser l'image
        print("🔍 YOLO: Démarrage de l'analyse avec le modèle YOLO")
        YOLOService.shared.analyzeImage(image) { result in
            DispatchQueue.main.async {
                isScanning = false
                
                switch result {
                case .success(let scanResult):
                    print("✅ YOLO: Analyse réussie - \(scanResult.detectedItems.count) éléments détectés")
                    self.scanResults = scanResult
                    self.showResults = true
                case .failure(let error):
                    print("❌ YOLO: Erreur lors de l'analyse - \(error.localizedDescription)")
                    self.errorMessage = "Erreur lors de l'analyse YOLO: \(error.localizedDescription)"
                    self.showError = true
                }
            }
        }
    }
}

// MARK: - Camera Preview View
struct CameraPreviewView: UIViewRepresentable {
    @ObservedObject var cameraManager: CameraManager
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: UIScreen.main.bounds)
        
        cameraManager.setupPreview(in: view)
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        // Mise à jour si nécessaire
    }
}

// MARK: - Scan Corners Animation
struct ScanCorners: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            // Coin haut gauche
            VStack {
                HStack {
                    Rectangle()
                        .fill(Color.green)
                        .frame(width: 30, height: 4)
                    Spacer()
                }
                HStack {
                    Rectangle()
                        .fill(Color.green)
                        .frame(width: 4, height: 30)
                    Spacer()
                }
            }
            
            // Coin haut droit
            VStack {
                HStack {
                    Spacer()
                    Rectangle()
                        .fill(Color.green)
                        .frame(width: 30, height: 4)
                }
                HStack {
                    Spacer()
                    Rectangle()
                        .fill(Color.green)
                        .frame(width: 4, height: 30)
                }
            }
            
            // Coin bas gauche
            VStack {
                Spacer()
                HStack {
                    Rectangle()
                        .fill(Color.green)
                        .frame(width: 4, height: 30)
                    Spacer()
                }
                HStack {
                    Rectangle()
                        .fill(Color.green)
                        .frame(width: 30, height: 4)
                    Spacer()
                }
            }
            
            // Coin bas droit
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Rectangle()
                        .fill(Color.green)
                        .frame(width: 4, height: 30)
                }
                HStack {
                    Spacer()
                    Rectangle()
                        .fill(Color.green)
                        .frame(width: 30, height: 4)
                }
            }
        }
        .opacity(animate ? 1.0 : 0.5)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

// MARK: - Camera Manager
class CameraManager: NSObject, ObservableObject {
    @Published var isFlashOn = false
    @Published var showImagePicker = false
    
    private var captureSession: AVCaptureSession?
    private var photoOutput: AVCapturePhotoOutput?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    
    func checkPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            setupCamera()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                if granted {
                    DispatchQueue.main.async {
                        self.setupCamera()
                    }
                }
            }
        default:
            break
        }
    }
    
    func setupCamera() {
        let session = AVCaptureSession()
        session.sessionPreset = .photo
        
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else {
            return
        }
        
        if session.canAddInput(input) {
            session.addInput(input)
        }
        
        let output = AVCapturePhotoOutput()
        if session.canAddOutput(output) {
            session.addOutput(output)
            photoOutput = output
        }
        
        captureSession = session
        session.startRunning()
    }
    
    func setupPreview(in view: UIView) {
        guard let session = captureSession else { return }
        
        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        preview.frame = view.bounds
        
        view.layer.addSublayer(preview)
        previewLayer = preview
    }
    
    func capturePhoto(completion: @escaping (UIImage?) -> Void) {
        guard let output = photoOutput else {
            completion(nil)
            return
        }
        
        let settings = AVCapturePhotoSettings()
        if isFlashOn {
            settings.flashMode = .on
        }
        
        let delegate = PhotoCaptureDelegate(completion: completion)
        output.capturePhoto(with: settings, delegate: delegate)
    }
    
    func toggleFlash() {
        isFlashOn.toggle()
    }
}

// MARK: - Photo Capture Delegate
class PhotoCaptureDelegate: NSObject, AVCapturePhotoCaptureDelegate {
    let completion: (UIImage?) -> Void
    
    init(completion: @escaping (UIImage?) -> Void) {
        self.completion = completion
    }
    
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else {
            completion(nil)
            return
        }
        completion(image)
    }
}

// Le service YOLO est maintenant dans YOLOService.swift

// MARK: - Models
struct ScanResult {
    let detectedItems: [DetectedItem]
    let image: UIImage
}

struct DetectedItem {
    let name: String
    let confidence: Double
    let type: DetectionType
}

enum DetectionType {
    case label
    case text
    case object
}

// MARK: - Scan Results View
struct ScanResultsView: View {
    @Environment(\.dismiss) var dismiss
    let results: ScanResult
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.6)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Image scannée
                        Image(uiImage: results.image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 300)
                            .cornerRadius(15)
                            .shadow(color: .black.opacity(0.3), radius: 10)
                            .padding(.horizontal, 20)
                            .padding(.top, 20)
                        
                        // Résultats
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Éléments détectés")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                            
                            ForEach(Array(results.detectedItems.enumerated()), id: \.offset) { index, item in
                                DetectedItemRow(item: item, index: index + 1)
                            }
                        }
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Résultats du scan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
}

// MARK: - Detected Item Row
struct DetectedItemRow: View {
    let item: DetectedItem
    let index: Int
    
    var body: some View {
        HStack(spacing: 15) {
            // Numéro
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue.opacity(0.8), Color.purple.opacity(0.8)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 40, height: 40)
                
                Text("\(index)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }
            
            // Informations
            VStack(alignment: .leading, spacing: 5) {
                Text(item.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                HStack {
                    Text(item.type == .object ? "Objet" : item.type == .text ? "Texte" : "Label")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Spacer()
                    
                    Text("\(Int(item.confidence * 100))%")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.green)
                }
            }
            
            Spacer()
            
            // Icône
            Image(systemName: iconForType(item.type))
                .font(.system(size: 20))
                .foregroundColor(.white.opacity(0.8))
        }
        .padding()
        .background(Color.white.opacity(0.15))
        .cornerRadius(12)
        .padding(.horizontal, 20)
    }
    
    private func iconForType(_ type: DetectionType) -> String {
        switch type {
        case .object: return "cube.fill"
        case .text: return "text.bubble.fill"
        case .label: return "tag.fill"
        }
    }
}

// MARK: - Image Picker
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.image = image
            }
            parent.dismiss()
        }
    }
}


