//
//  UserGarageService.swift
//  mecaLens1
//
//  Service pour gérer le garage collaboratif de l'utilisateur
//

import Foundation

@MainActor
class UserGarageService: ObservableObject {
    static let shared = UserGarageService()
    
    @Published var userGarage: UserGarage?
    
    private let persistence = UserGaragePersistence.shared
    
    private init() {
        loadGarage()
    }
    
    // MARK: - Garage Loading
    func loadGarage() {
        if let userId = UserManager.shared.currentUser?.id {
            userGarage = persistence.loadGarage(for: userId)
            
            // Créer un garage si inexistant
            if userGarage == nil {
                userGarage = UserGarage(userId: userId)
                saveGarage()
            }
        }
    }
    
    func saveGarage() {
        guard let garage = userGarage else { return }
        persistence.saveGarage(garage)
    }
    
    // MARK: - Parts Management
    func addScannedPart(_ part: GaragePart) {
        guard var garage = userGarage else { return }
        
        // Vérifier si la pièce n'existe pas déjà
        if !garage.scannedParts.contains(where: { $0.partId == part.partId }) {
            garage.scannedParts.append(part)
            garage.updatedAt = Date()
            userGarage = garage
            saveGarage()
        }
    }
    
    func addStudiedPart(_ part: GaragePart) {
        guard var garage = userGarage else { return }
        
        // Vérifier si la pièce n'existe pas déjà
        if !garage.studiedParts.contains(where: { $0.partId == part.partId }) {
            garage.studiedParts.append(part)
            garage.updatedAt = Date()
            userGarage = garage
            saveGarage()
        }
    }
    
    func addObservation(_ observation: GarageObservation) {
        guard var garage = userGarage else { return }
        garage.observations.append(observation)
        garage.updatedAt = Date()
        userGarage = garage
        saveGarage()
    }
    
    func getObservations(for partId: String) -> [GarageObservation] {
        return userGarage?.observations.filter { $0.partId == partId } ?? []
    }
    
    // MARK: - Sharing
    func generateShareLink() -> String {
        guard var garage = userGarage else { return "" }
        
        // Générer un lien unique
        let shareId = UUID().uuidString.prefix(8)
        garage.shareLink = "mecalens://garage/\(shareId)"
        garage.isPublic = true
        userGarage = garage
        saveGarage()
        
        return garage.shareLink ?? ""
    }
    
    func loadGarageByShareLink(_ shareLink: String) -> UserGarage? {
        return persistence.loadGarageByShareLink(shareLink)
    }
}

// MARK: - User Garage Persistence
@MainActor
class UserGaragePersistence: ObservableObject {
    static let shared = UserGaragePersistence()
    
    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private init() {}
    
    func saveGarage(_ garage: UserGarage) {
        let fileName = "garage_\(garage.userId).json"
        let url = documentsURL.appendingPathComponent(fileName)
        
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(garage)
            try data.write(to: url)
        } catch {
            print("Error saving garage: \(error)")
        }
    }
    
    func loadGarage(for userId: String) -> UserGarage? {
        let fileName = "garage_\(userId).json"
        let url = documentsURL.appendingPathComponent(fileName)
        
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(UserGarage.self, from: data)
        } catch {
            print("Error loading garage: \(error)")
            return nil
        }
    }
    
    func loadGarageByShareLink(_ shareLink: String) -> UserGarage? {
        // Chercher dans tous les fichiers garage
        let fileManager = FileManager.default
        guard let files = try? fileManager.contentsOfDirectory(at: documentsURL, includingPropertiesForKeys: nil) else {
            return nil
        }
        
        for file in files where file.lastPathComponent.hasPrefix("garage_") {
            if let data = try? Data(contentsOf: file),
               let garage = try? JSONDecoder().decode(UserGarage.self, from: data),
               garage.shareLink == shareLink {
                return garage
            }
        }
        
        return nil
    }
}

