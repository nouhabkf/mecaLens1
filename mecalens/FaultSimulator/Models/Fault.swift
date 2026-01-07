// File: Fault.swift
//
//  Fault.swift
//  mecaLens1
//
//  Modèles pour le simulateur d'avarie

import Foundation
import SwiftUI

// MARK: - Symptom
enum Symptom: String, Codable, CaseIterable {
    case noise = "Bruit"
    case vibration = "Vibration"
    case smoke = "Fumée"
    case smell = "Odeur"
    case overheating = "Surchauffe"
    case powerLoss = "Perte de puissance"
    case hardStart = "Démarrage difficile"
    case other = "Autre"
    
    var icon: String {
        switch self {
        case .noise: return "speaker.wave.2.fill"
        case .vibration: return "waveform.path"
        case .smoke: return "cloud.fill"
        case .smell: return "nose.fill"
        case .overheating: return "thermometer.sun.fill"
        case .powerLoss: return "bolt.slash.fill"
        case .hardStart: return "power"
        case .other: return "exclamationmark.triangle.fill"
        }
    }
}

// MARK: - Fault Context
struct FaultContext: Codable {
    var symptom: Symptom
    var speed: Int? // km/h
    var rpm: Int? // tours/min
    var load: String? // "légère", "normale", "forte"
    var temperature: String? // "froide", "normale", "chaude"
    var additionalNotes: String?
    
    init(
        symptom: Symptom,
        speed: Int? = nil,
        rpm: Int? = nil,
        load: String? = nil,
        temperature: String? = nil,
        additionalNotes: String? = nil
    ) {
        self.symptom = symptom
        self.speed = speed
        self.rpm = rpm
        self.load = load
        self.temperature = temperature
        self.additionalNotes = additionalNotes
    }
}

// MARK: - Possible Cause
struct PossibleCause: Identifiable, Codable {
    let id: UUID
    var title: String
    var description: String
    var probability: Double // 0.0 - 1.0
    var partIds: [String] // IDs des pièces concernées
    var animationType: AnimationType
    var diagnosticSteps: [DiagnosticStep]
    var shortTermActions: [String]
    var longTermActions: [String]
    var urgency: UrgencyLevel
    
    enum AnimationType: String, Codable {
        case rotation = "rotation"
        case leak = "leak"
        case smoke = "smoke"
        case vibration = "vibration"
        case none = "none"
    }
    
    enum UrgencyLevel: String, Codable {
        case low = "Faible"
        case medium = "Moyenne"
        case high = "Haute"
        case critical = "Critique"
        
        var color: Color {
            switch self {
            case .low: return .green
            case .medium: return .yellow
            case .high: return Color(red: 0.6, green: 0.4, blue: 0.8)
            case .critical: return .red
            }
        }
    }
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        probability: Double,
        partIds: [String] = [],
        animationType: AnimationType = .none,
        diagnosticSteps: [DiagnosticStep] = [],
        shortTermActions: [String] = [],
        longTermActions: [String] = [],
        urgency: UrgencyLevel = .medium
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.probability = probability
        self.partIds = partIds
        self.animationType = animationType
        self.diagnosticSteps = diagnosticSteps
        self.shortTermActions = shortTermActions
        self.longTermActions = longTermActions
        self.urgency = urgency
    }
}

// MARK: - Diagnostic Step
struct DiagnosticStep: Identifiable, Codable {
    let id: UUID
    var title: String
    var description: String
    var isCompleted: Bool
    
    init(id: UUID = UUID(), title: String, description: String, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.description = description
        self.isCompleted = isCompleted
    }
}

// MARK: - Fault Diagnosis
struct FaultDiagnosis: Identifiable, Codable {
    let id: UUID
    var context: FaultContext
    var possibleCauses: [PossibleCause]
    var createdAt: Date
    var resolvedAt: Date?
    var resolutionStatus: ResolutionStatus?
    var feedback: String?
    var feedbackPhotos: [Data]
    
    enum ResolutionStatus: String, Codable {
        case resolved = "Résolu"
        case notResolved = "Non résolu"
        case sentToGarage = "Envoyé au garage"
    }
    
    init(
        id: UUID = UUID(),
        context: FaultContext,
        possibleCauses: [PossibleCause] = [],
        createdAt: Date = Date(),
        resolvedAt: Date? = nil,
        resolutionStatus: ResolutionStatus? = nil,
        feedback: String? = nil,
        feedbackPhotos: [Data] = []
    ) {
        self.id = id
        self.context = context
        self.possibleCauses = possibleCauses
        self.createdAt = createdAt
        self.resolvedAt = resolvedAt
        self.resolutionStatus = resolutionStatus
        self.feedback = feedback
        self.feedbackPhotos = feedbackPhotos
    }
    
    var feedbackImages: [UIImage] {
        feedbackPhotos.compactMap { UIImage(data: $0) }
    }
}

