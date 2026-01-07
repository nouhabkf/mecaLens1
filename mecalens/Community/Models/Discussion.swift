//
//  Discussion.swift
//  mecaLens1
//
//  Modèles pour les discussions contextuelles (StackOverflow mécanique)
//

import Foundation
import SwiftUI

// MARK: - Discussion (Question principale)
struct Discussion: Identifiable, Codable {
    let id: UUID
    let partId: String? // ID de la pièce liée (optionnel)
    let vehicleId: UUID? // ID du véhicule (si depuis carnet d'entretien)
    let authorId: String // ID de l'utilisateur
    let authorName: String
    let title: String // Question courte (max 2 lignes)
    let content: String // Description détaillée
    let symptomType: SymptomType?
    let conditions: DiscussionConditions?
    let category: DiscussionCategory
    let createdAt: Date
    var updatedAt: Date
    var isResolved: Bool
    var resolvedAnswerId: UUID?
    var viewCount: Int
    var answerCount: Int
    var likeCount: Int
    var shareCount: Int
    var likedBy: [String] // IDs des utilisateurs qui ont liké
    
    // Photos associées
    var photos: [Data]
    
    init(
        id: UUID = UUID(),
        partId: String? = nil,
        vehicleId: UUID? = nil,
        authorId: String,
        authorName: String,
        title: String,
        content: String,
        symptomType: SymptomType? = nil,
        conditions: DiscussionConditions? = nil,
        category: DiscussionCategory = .question,
        photos: [Data] = []
    ) {
        self.id = id
        self.partId = partId
        self.vehicleId = vehicleId
        self.authorId = authorId
        self.authorName = authorName
        self.title = title
        self.content = content
        self.symptomType = symptomType
        self.conditions = conditions
        self.category = category
        self.photos = photos
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isResolved = false
        self.resolvedAnswerId = nil
        self.viewCount = 0
        self.answerCount = 0
        self.likeCount = 0
        self.shareCount = 0
        self.likedBy = []
    }
    
    var photoImages: [UIImage] {
        photos.compactMap { UIImage(data: $0) }
    }
}

// MARK: - Answer (Réponse)
struct Answer: Identifiable, Codable {
    let id: UUID
    let discussionId: UUID
    let authorId: String
    let authorName: String
    let content: String
    let answerType: AnswerType
    var isConfirmed: Bool // Confirmée par plusieurs utilisateurs
    var confirmationCount: Int
    var createdAt: Date
    var updatedAt: Date
    
    // Photos de preuve
    var photos: [Data]
    
    // Références (liens vers autres discussions ou pièces)
    var relatedPartIds: [String]
    var relatedDiscussionIds: [UUID]
    
    init(
        id: UUID = UUID(),
        discussionId: UUID,
        authorId: String,
        authorName: String,
        content: String,
        answerType: AnswerType,
        photos: [Data] = [],
        relatedPartIds: [String] = [],
        relatedDiscussionIds: [UUID] = []
    ) {
        self.id = id
        self.discussionId = discussionId
        self.authorId = authorId
        self.authorName = authorName
        self.content = content
        self.answerType = answerType
        self.photos = photos
        self.relatedPartIds = relatedPartIds
        self.relatedDiscussionIds = relatedDiscussionIds
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isConfirmed = false
        self.confirmationCount = 0
    }
    
    var photoImages: [UIImage] {
        photos.compactMap { UIImage(data: $0) }
    }
}

// MARK: - Symptom Type
enum SymptomType: String, Codable, CaseIterable {
    case noise = "Bruit"
    case smell = "Odeur"
    case vibration = "Vibration"
    case warningLight = "Voyant"
    case performance = "Performance"
    case other = "Autre"
    
    var icon: String {
        switch self {
        case .noise: return "waveform"
        case .smell: return "nose.fill"
        case .vibration: return "iphone.radiowaves.left.and.right"
        case .warningLight: return "exclamationmark.triangle.fill"
        case .performance: return "gauge.high"
        case .other: return "ellipsis.circle"
        }
    }
}

// MARK: - Discussion Conditions
struct DiscussionConditions: Codable {
    var temperature: TemperatureCondition?
    var state: VehicleState?
    var speed: String? // Ex: "à 60 km/h", "au ralenti"
    
    enum TemperatureCondition: String, Codable {
        case cold = "À froid"
        case hot = "À chaud"
        case both = "Froid et chaud"
    }
    
    enum VehicleState: String, Codable {
        case running = "Véhicule en marche"
        case stopped = "Véhicule à l'arrêt"
        case starting = "Au démarrage"
    }
}

// MARK: - Discussion Category
enum DiscussionCategory: String, Codable, CaseIterable {
    case question = "Question"
    case observation = "Observation terrain"
    case experience = "Retour d'expérience"
    case verification = "Vérification utile"
    
    var icon: String {
        switch self {
        case .question: return "questionmark.circle.fill"
        case .observation: return "eye.fill"
        case .experience: return "hand.raised.fill"
        case .verification: return "checkmark.seal.fill"
        }
    }
}

// MARK: - Answer Type
enum AnswerType: String, Codable, CaseIterable {
    case experience = "Expérience vécue"
    case verification = "Vérification simple"
    case commonMistake = "Erreur fréquente"
    case visualObservation = "Observation visuelle"
    
    var icon: String {
        switch self {
        case .experience: return "wrench.and.screwdriver.fill"
        case .verification: return "magnifyingglass"
        case .commonMistake: return "exclamationmark.triangle.fill"
        case .visualObservation: return "camera.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .experience: return .blue
        case .verification: return .green
        case .commonMistake: return .orange
        case .visualObservation: return .purple
        }
    }
}

// MARK: - Answer Confirmation
struct AnswerConfirmation: Identifiable, Codable {
    let id: UUID
    let answerId: UUID
    let userId: String
    let createdAt: Date
    
    init(id: UUID = UUID(), answerId: UUID, userId: String) {
        self.id = id
        self.answerId = answerId
        self.userId = userId
        self.createdAt = Date()
    }
}

