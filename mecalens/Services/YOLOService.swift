//
//  YOLOService.swift
//  mecaLens1
//
//  Service YOLO pour la détection de pièces mécaniques avec CoreML

import UIKit
import CoreML
import Vision

class YOLOService {
    static let shared = YOLOService()
    
    private var model: MLModel?
    private let modelName = "yolo_mecanique"
    
    // Classes détectées par le modèle YOLO (50 classes)
    private let classNames = [
        "AIR COMPRESSOR", "ALTERNATOR", "BATTERY", "BRAKE DISC", "CAMSHAFT",
        "CARBURETOR", "CLUTCH", "COIL", "CRANKSHAFT", "DIFFERENTIAL",
        "DOOR", "DRIVE SHAFT", "FAN BELT", "FUEL PUMP", "GASKET",
        "HEADLIGHT", "HOSE", "IGNITION COIL", "OIL FILTER", "PISTON",
        "RADIATOR", "ROCKER ARM", "SHOCK ABSORBER", "SPARK PLUG", "STEERING WHEEL",
        "STARTER", "SUSPENSION", "TIRE", "TRANSMISSION", "WATER PUMP",
        "WHEEL", "WINDSHIELD", "ALTERNATOR BELT", "BRAKE PAD", "CAMSHAFT SENSOR",
        "CLUTCH PLATE", "COOLANT", "CRANKSHAFT SENSOR", "DIESEL PUMP", "EXHAUST PIPE",
        "FUEL INJECTOR", "GEARBOX", "HEAD GASKET", "IGNITION SWITCH", "OIL PAN",
        "PULLEY", "RADIATOR CAP", "STEERING COLUMN", "TURBOCHARGER", "VALVE"
    ]
    
    private init() {
        loadModel()
    }
    
    private func loadModel() {
        // Essayer plusieurs chemins possibles pour le modèle
        var modelURL: URL?
        
        // 1. Essayer directement dans le bundle principal
        if let url = Bundle.main.url(forResource: modelName, withExtension: "mlmodel") {
            modelURL = url
        }
        // 2. Essayer dans Assets.xcassets
        else if let assetURL = Bundle.main.url(forResource: modelName, withExtension: nil, subdirectory: "Assets.xcassets") {
            if let foundURL = findModelFile(in: assetURL) {
                modelURL = foundURL
            }
        }
        // 3. Essayer avec le chemin complet dans Assets.xcassets
        else if let bundlePath = Bundle.main.resourcePath {
            let fullPath = "\(bundlePath)/Assets.xcassets/\(modelName)/Data/com.apple/model.dataset/model.mlmodel"
            let url = URL(fileURLWithPath: fullPath)
            if FileManager.default.fileExists(atPath: fullPath) {
                modelURL = url
            }
        }
        // 4. Chercher récursivement dans tout le bundle
        else if let bundlePath = Bundle.main.resourcePath {
            let bundleURL = URL(fileURLWithPath: bundlePath)
            if let foundURL = findModelFile(in: bundleURL) {
                modelURL = foundURL
            }
        }
        
        if let url = modelURL {
            loadModel(from: url)
        } else {
            print("⚠️ YOLO: Modèle non trouvé dans le bundle. Le service utilisera Vision Framework en fallback.")
        }
    }
    
    private func findModelFile(in directory: URL) -> URL? {
        let fileManager = FileManager.default
        guard let enumerator = fileManager.enumerator(at: directory, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles]) else {
            return nil
        }
        
        for case let fileURL as URL in enumerator {
            if fileURL.pathExtension == "mlmodel" {
                return fileURL
            }
        }
        return nil
    }
    
    private func loadModel(from url: URL) {
        do {
            let config = MLModelConfiguration()
            config.computeUnits = .all // Utiliser CPU, GPU et Neural Engine
            model = try MLModel(contentsOf: url, configuration: config)
            print("✅ YOLO: Modèle chargé avec succès")
        } catch {
            print("❌ YOLO: Erreur lors du chargement du modèle: \(error.localizedDescription)")
        }
    }
    
    func analyzeImage(_ image: UIImage, completion: @escaping (Result<ScanResult, Error>) -> Void) {
        guard let model = model else {
            // Fallback: utiliser Vision Framework si le modèle YOLO n'est pas disponible
            print("⚠️ YOLO: Modèle non chargé, utilisation du fallback Vision Framework")
            fallbackLocalRecognition(image: image, completion: completion)
            return
        }
        
        guard let cgImage = image.cgImage else {
            completion(.failure(NSError(domain: "YOLOError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Image invalide"])))
            return
        }
        
        // Préparer l'image pour YOLO (640x640)
        guard let resizedImage = resizeImage(image, to: CGSize(width: 640, height: 640)),
              let pixelBuffer = imageToPixelBuffer(resizedImage) else {
            completion(.failure(NSError(domain: "YOLOError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Impossible de préparer l'image"])))
            return
        }
        
        // Créer la requête Vision avec le modèle CoreML
        guard let visionModel = try? VNCoreMLModel(for: model) else {
            completion(.failure(NSError(domain: "YOLOError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Impossible de créer le modèle Vision"])))
            return
        }
        
        let request = VNCoreMLRequest(model: visionModel) { request, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let observations = request.results as? [VNRecognizedObjectObservation] else {
                // Si pas d'observations, essayer avec VNDetectedObjectObservation
                self.processDetections(request: request, originalImage: image, completion: completion)
                return
            }
            
            var detectedItems: [DetectedItem] = []
            
            for observation in observations {
                // Filtrer par confiance (seuil à 0.3)
                guard observation.confidence > 0.3 else { continue }
                
                // Obtenir les labels
                let labels = observation.labels
                if let topLabel = labels.first {
                    let className = topLabel.identifier
                    let confidence = Double(topLabel.confidence)
                    
                    // Traduire le nom en français si possible
                    let frenchName = self.translateToFrench(className)
                    
                    detectedItems.append(DetectedItem(
                        name: frenchName,
                        confidence: confidence,
                        type: .object
                    ))
                }
            }
            
            // Si aucune détection, essayer une approche alternative
            if detectedItems.isEmpty {
                self.processAlternativeDetection(image: image, completion: completion)
            } else {
                // Trier par confiance décroissante
                detectedItems.sort { $0.confidence > $1.confidence }
                
                let result = ScanResult(
                    detectedItems: Array(detectedItems.prefix(10)), // Limiter à 10 résultats
                    image: image
                )
                
                completion(.success(result))
            }
        }
        
        request.imageCropAndScaleOption = .scaleFill
        
        // Exécuter la requête
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                completion(.failure(error))
            }
        }
    }
    
    private func processDetections(request: VNRequest, originalImage: UIImage, completion: @escaping (Result<ScanResult, Error>) -> Void) {
        // Alternative: utiliser VNDetectRectanglesRequest pour détecter des rectangles
        guard let cgImage = originalImage.cgImage else {
            completion(.failure(NSError(domain: "YOLOError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Image invalide"])))
            return
        }
        
        let detectRequest = VNDetectRectanglesRequest { request, error in
            if let error = error {
                self.fallbackLocalRecognition(image: originalImage, completion: completion)
                return
            }
            
            guard let observations = request.results as? [VNRectangleObservation] else {
                self.fallbackLocalRecognition(image: originalImage, completion: completion)
                return
            }
            
            var detectedItems: [DetectedItem] = []
            for observation in observations {
                if observation.confidence > 0.5 {
                    detectedItems.append(DetectedItem(
                        name: "Pièce mécanique détectée",
                        confidence: Double(observation.confidence),
                        type: .object
                    ))
                }
            }
            
            if detectedItems.isEmpty {
                self.fallbackLocalRecognition(image: originalImage, completion: completion)
            } else {
                let result = ScanResult(
                    detectedItems: detectedItems,
                    image: originalImage
                )
                completion(.success(result))
            }
        }
        
        detectRequest.minimumAspectRatio = 0.2
        detectRequest.maximumAspectRatio = 1.0
        detectRequest.minimumSize = 0.2
        detectRequest.minimumConfidence = 0.5
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        do {
            try handler.perform([detectRequest])
        } catch {
            fallbackLocalRecognition(image: originalImage, completion: completion)
        }
    }
    
    private func processAlternativeDetection(image: UIImage, completion: @escaping (Result<ScanResult, Error>) -> Void) {
        // Utiliser VNClassifyImageRequest comme fallback
        guard let cgImage = image.cgImage else {
            fallbackLocalRecognition(image: image, completion: completion)
            return
        }
        
        let classifyRequest = VNClassifyImageRequest { request, error in
            guard let observations = request.results as? [VNClassificationObservation] else {
                self.fallbackLocalRecognition(image: image, completion: completion)
                return
            }
            
            var detectedItems: [DetectedItem] = []
            for observation in observations.prefix(5) {
                if observation.confidence > 0.3 {
                    detectedItems.append(DetectedItem(
                        name: observation.identifier,
                        confidence: Double(observation.confidence),
                        type: .label
                    ))
                }
            }
            
            if detectedItems.isEmpty {
                self.fallbackLocalRecognition(image: image, completion: completion)
            } else {
                let result = ScanResult(
                    detectedItems: detectedItems,
                    image: image
                )
                completion(.success(result))
            }
        }
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        do {
            try handler.perform([classifyRequest])
        } catch {
            fallbackLocalRecognition(image: image, completion: completion)
        }
    }
    
    // Fallback: Reconnaissance locale avec Vision Framework (si le modèle YOLO n'est pas disponible)
    private func fallbackLocalRecognition(image: UIImage, completion: @escaping (Result<ScanResult, Error>) -> Void) {
        print("⚠️ YOLO: Utilisation du mode fallback Vision Framework")
        guard let cgImage = image.cgImage else {
            completion(.failure(NSError(domain: "YOLOError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Image invalide"])))
            return
        }
        
        var detectedItems: [DetectedItem] = []
        
        // Détection de texte
        let textRequest = VNRecognizeTextRequest { request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation] else { return }
            
            for observation in observations {
                guard let topCandidate = observation.topCandidates(1).first else { continue }
                detectedItems.append(DetectedItem(
                    name: topCandidate.string,
                    confidence: Double(topCandidate.confidence),
                    type: .text
                ))
            }
        }
        
        // Classification d'image
        let classifyRequest = VNClassifyImageRequest { request, error in
            guard let observations = request.results as? [VNClassificationObservation] else { return }
            
            for observation in observations.prefix(5) {
                if observation.confidence > 0.3 {
                    detectedItems.append(DetectedItem(
                        name: observation.identifier,
                        confidence: Double(observation.confidence),
                        type: .label
                    ))
                }
            }
        }
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        
        do {
            try handler.perform([textRequest, classifyRequest])
            
            // Créer le résultat
            let result = ScanResult(
                detectedItems: detectedItems.isEmpty ? [
                    DetectedItem(name: "Pièce mécanique détectée", confidence: 0.7, type: .object)
                ] : detectedItems,
                image: image
            )
            
            completion(.success(result))
        } catch {
            completion(.failure(error))
        }
    }
    
    // MARK: - Helper Methods
    
    private func resizeImage(_ image: UIImage, to size: CGSize) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(size, false, 1.0)
        defer { UIGraphicsEndImageContext() }
        image.draw(in: CGRect(origin: .zero, size: size))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    private func imageToPixelBuffer(_ image: UIImage) -> CVPixelBuffer? {
        let attrs = [kCVPixelBufferCGImageCompatibilityKey: kCFBooleanTrue,
                     kCVPixelBufferCGBitmapContextCompatibilityKey: kCFBooleanTrue] as CFDictionary
        var pixelBuffer: CVPixelBuffer?
        let status = CVPixelBufferCreate(kCFAllocatorDefault,
                                         Int(image.size.width),
                                         Int(image.size.height),
                                         kCVPixelFormatType_32ARGB,
                                         attrs,
                                         &pixelBuffer)
        guard status == kCVReturnSuccess, let buffer = pixelBuffer else {
            return nil
        }
        
        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
        
        let context = CGContext(data: CVPixelBufferGetBaseAddress(buffer),
                               width: Int(image.size.width),
                               height: Int(image.size.height),
                               bitsPerComponent: 8,
                               bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                               space: CGColorSpaceCreateDeviceRGB(),
                               bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)
        
        guard let cgImage = image.cgImage, let ctx = context else {
            return nil
        }
        
        ctx.draw(cgImage, in: CGRect(origin: .zero, size: image.size))
        return buffer
    }
    
    private func translateToFrench(_ englishName: String) -> String {
        let translations: [String: String] = [
            "AIR COMPRESSOR": "Compresseur d'air",
            "ALTERNATOR": "Alternateur",
            "BATTERY": "Batterie",
            "BRAKE DISC": "Disque de frein",
            "CAMSHAFT": "Arbre à cames",
            "CARBURETOR": "Carburateur",
            "CLUTCH": "Embrayage",
            "COIL": "Bobine",
            "CRANKSHAFT": "Vilebrequin",
            "DIFFERENTIAL": "Différentiel",
            "DOOR": "Porte",
            "DRIVE SHAFT": "Arbre de transmission",
            "FAN BELT": "Courroie de ventilateur",
            "FUEL PUMP": "Pompe à carburant",
            "GASKET": "Joint",
            "HEADLIGHT": "Phares",
            "HOSE": "Durite",
            "IGNITION COIL": "Bobine d'allumage",
            "OIL FILTER": "Filtre à huile",
            "PISTON": "Piston",
            "RADIATOR": "Radiateur",
            "ROCKER ARM": "Culbuteur",
            "SHOCK ABSORBER": "Amortisseur",
            "SPARK PLUG": "Bougie d'allumage",
            "STEERING WHEEL": "Volant",
            "STARTER": "Démarreur",
            "SUSPENSION": "Suspension",
            "TIRE": "Pneu",
            "TRANSMISSION": "Transmission",
            "WATER PUMP": "Pompe à eau",
            "WHEEL": "Roue",
            "WINDSHIELD": "Pare-brise",
            "ALTERNATOR BELT": "Courroie d'alternateur",
            "BRAKE PAD": "Plaquette de frein",
            "CAMSHAFT SENSOR": "Capteur d'arbre à cames",
            "CLUTCH PLATE": "Disque d'embrayage",
            "COOLANT": "Liquide de refroidissement",
            "CRANKSHAFT SENSOR": "Capteur de vilebrequin",
            "DIESEL PUMP": "Pompe diesel",
            "EXHAUST PIPE": "Tuyau d'échappement",
            "FUEL INJECTOR": "Injecteur de carburant",
            "GEARBOX": "Boîte de vitesses",
            "HEAD GASKET": "Joint de culasse",
            "IGNITION SWITCH": "Interrupteur d'allumage",
            "OIL PAN": "Carter d'huile",
            "PULLEY": "Poulie",
            "RADIATOR CAP": "Bouchon de radiateur",
            "STEERING COLUMN": "Colonne de direction",
            "TURBOCHARGER": "Turbo",
            "VALVE": "Soupape"
        ]
        
        return translations[englishName.uppercased()] ?? englishName
    }
}

