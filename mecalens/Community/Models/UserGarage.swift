//
//  UserGarage.swift
//  mecaLens1
//
//  Garage collaboratif de l'utilisateur (pièces scannées/étudiées)
//

import Foundation
import SwiftUI

// MARK: - User Garage
struct UserGarage: Identifiable, Codable {
    let id: UUID
    let userId: String
    var name: String
    var isPublic: Bool
    var shareLink: String? // Lien de partage unique
    var createdAt: Date
    var updatedAt: Date
    
    // Pièces organisées
    var scannedParts: [GaragePart] // Pièces scannées
    var studiedParts: [GaragePart] // Pièces étudiées
    var observations: [GarageObservation] // Observations ajoutées
    
    init(
        id: UUID = UUID(),
        userId: String,
        name: String = "Mon garage",
        isPublic: Bool = false
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.isPublic = isPublic
        self.shareLink = nil
        self.createdAt = Date()
        self.updatedAt = Date()
        self.scannedParts = []
        self.studiedParts = []
        self.observations = []
    }
    
    // Organiser par système
    func partsBySystem() -> [String: [GaragePart]] {
        var grouped: [String: [GaragePart]] = [:]
        let allParts = scannedParts + studiedParts
        
        for part in allParts {
            if grouped[part.system] == nil {
                grouped[part.system] = []
            }
            grouped[part.system]?.append(part)
        }
        
        return grouped
    }
    
    // Organiser par véhicule
    func partsByVehicle() -> [UUID: [GaragePart]] {
        var grouped: [UUID: [GaragePart]] = [:]
        let allParts = scannedParts + studiedParts
        
        for part in allParts {
            if let vehicleId = part.vehicleId {
                if grouped[vehicleId] == nil {
                    grouped[vehicleId] = []
                }
                grouped[vehicleId]?.append(part)
            }
        }
        
        return grouped
    }
}

// MARK: - Garage Part
struct GaragePart: Identifiable, Codable {
    let id: UUID
    let partId: String // ID de la pièce dans la bibliothèque
    var partName: String
    var system: String // Système (moteur, freinage, etc.)
    var vehicleId: UUID? // Véhicule associé (si depuis carnet)
    var addedAt: Date
    var source: PartSource
    var notes: String? // Notes personnelles
    var photos: [Data] // Photos personnelles
    
    enum PartSource: String, Codable {
        case scanned = "Scannée"
        case studied = "Étudiée"
        case shared = "Partagée"
    }
    
    init(
        id: UUID = UUID(),
        partId: String,
        partName: String,
        system: String,
        vehicleId: UUID? = nil,
        source: PartSource,
        notes: String? = nil,
        photos: [Data] = []
    ) {
        self.id = id
        self.partId = partId
        self.partName = partName
        self.system = system
        self.vehicleId = vehicleId
        self.source = source
        self.notes = notes
        self.photos = photos
        self.addedAt = Date()
    }
    
    var photoImages: [UIImage] {
        photos.compactMap { UIImage(data: $0) }
    }
}

// MARK: - Garage Observation
struct GarageObservation: Identifiable, Codable {
    let id: UUID
    let partId: String
    var content: String
    var createdAt: Date
    var photos: [Data]
    
    init(
        id: UUID = UUID(),
        partId: String,
        content: String,
        photos: [Data] = []
    ) {
        self.id = id
        self.partId = partId
        self.content = content
        self.photos = photos
        self.createdAt = Date()
    }
    
    var photoImages: [UIImage] {
        photos.compactMap { UIImage(data: $0) }
    }
}

