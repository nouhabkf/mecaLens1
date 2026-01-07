//
//  MaintenanceEntry.swift
//  mecaLens1
//
//  Modèle pour une entrée du journal d'entretien (chronologique)
//

import Foundation
import SwiftUI

// MARK: - Maintenance Entry (Journal Entry)
struct MaintenanceEntry: Identifiable, Codable {
    let id: UUID
    let vehicleId: UUID
    var date: Date
    var mileage: Int
    var entryType: EntryType
    var title: String
    var notes: String // Notes libres de l'utilisateur
    var photos: [Data] // Photos avant/après/pièces
    var relatedPartIds: [String] // Liens vers bibliothèque (optionnel)
    var cost: Double?
    var mechanicName: String?
    var status: EntryStatus
    var reminderDate: Date? // Rappel optionnel (date)
    var reminderMileage: Int? // Rappel optionnel (km)
    var createdAt: Date
    var updatedAt: Date
    
    // Suggestions IA (non imposées, juste affichées)
    var aiSuggestions: AISuggestions?
    
    init(
        id: UUID = UUID(),
        vehicleId: UUID,
        date: Date = Date(),
        mileage: Int,
        entryType: EntryType,
        title: String,
        notes: String = "",
        photos: [Data] = [],
        relatedPartIds: [String] = [],
        cost: Double? = nil,
        mechanicName: String? = nil,
        status: EntryStatus = .active,
        reminderDate: Date? = nil,
        reminderMileage: Int? = nil,
        aiSuggestions: AISuggestions? = nil
    ) {
        self.id = id
        self.vehicleId = vehicleId
        self.date = date
        self.mileage = mileage
        self.entryType = entryType
        self.title = title
        self.notes = notes
        self.photos = photos
        self.relatedPartIds = relatedPartIds
        self.cost = cost
        self.mechanicName = mechanicName
        self.status = status
        self.reminderDate = reminderDate
        self.reminderMileage = reminderMileage
        self.aiSuggestions = aiSuggestions
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    var photoImages: [UIImage] {
        photos.compactMap { UIImage(data: $0) }
    }
    
    var hasReminder: Bool {
        reminderDate != nil || reminderMileage != nil
    }
    
    var isReminderDue: Bool {
        if let reminderDate = reminderDate {
            return Date() >= reminderDate
        }
        return false
    }
}

// MARK: - Entry Type
enum EntryType: String, Codable, CaseIterable {
    case maintenance = "Entretien"
    case observation = "Observation"
    case diagnostic = "Diagnostic personnel"
    case repair = "Réparation"
    case note = "Note"
    
    var icon: String {
        switch self {
        case .maintenance: return "wrench.and.screwdriver.fill"
        case .observation: return "eye.fill"
        case .diagnostic: return "stethoscope"
        case .repair: return "hammer.fill"
        case .note: return "note.text"
        }
    }
    
    var color: Color {
        switch self {
        case .maintenance: return .blue
        case .observation: return .orange
        case .diagnostic: return .purple
        case .repair: return .red
        case .note: return .gray
        }
    }
}

// MARK: - Entry Status
enum EntryStatus: String, Codable {
    case active = "À surveiller"
    case inProgress = "En cours"
    case completed = "Fait"
    case resolved = "Résolu"
    
    var icon: String {
        switch self {
        case .active: return "bell.fill"
        case .inProgress: return "arrow.triangle.2.circlepath"
        case .completed: return "checkmark.circle.fill"
        case .resolved: return "checkmark.seal.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .active: return .orange
        case .inProgress: return .blue
        case .completed: return .green
        case .resolved: return .gray
        }
    }
}

// MARK: - AI Suggestions (Assistance, pas décision)
struct AISuggestions: Codable {
    var possibleCauses: [String] // Hypothèses possibles
    var questionsToAsk: [String] // Questions à se poser
    var thingsToCheck: [String] // Éléments à vérifier
    var relatedParts: [String] // Pièces potentiellement liées (IDs)
    var reformulatedNotes: String? // Notes reformulées proprement
    
    init(
        possibleCauses: [String] = [],
        questionsToAsk: [String] = [],
        thingsToCheck: [String] = [],
        relatedParts: [String] = [],
        reformulatedNotes: String? = nil
    ) {
        self.possibleCauses = possibleCauses
        self.questionsToAsk = questionsToAsk
        self.thingsToCheck = thingsToCheck
        self.relatedParts = relatedParts
        self.reformulatedNotes = reformulatedNotes
    }
}

