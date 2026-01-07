//
//  Reminder.swift
//  mecaLens1
//
//  Modèle pour les rappels/TODO du carnet d'entretien
//

import Foundation
import SwiftUI

struct Reminder: Identifiable, Codable {
    let id: UUID
    let vehicleId: UUID
    var title: String
    var description: String?
    var reminderType: ReminderType
    var isCompleted: Bool
    var completedAt: Date?
    var createdAt: Date
    var updatedAt: Date
    
    enum ReminderType: String, Codable, CaseIterable {
        case oilChange = "Vidange"
        case diagnostic = "Diagnostic"
        case inspection = "Inspection"
        case repair = "Réparation"
        case other = "Autre"
        
        var icon: String {
            switch self {
            case .oilChange: return "drop.fill"
            case .diagnostic: return "stethoscope"
            case .inspection: return "magnifyingglass"
            case .repair: return "wrench.and.screwdriver.fill"
            case .other: return "bell.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .oilChange: return .blue
            case .diagnostic: return .purple
            case .inspection: return .orange
            case .repair: return .red
            case .other: return .gray
            }
        }
    }
    
    init(
        id: UUID = UUID(),
        vehicleId: UUID,
        title: String,
        description: String? = nil,
        reminderType: ReminderType,
        isCompleted: Bool = false,
        completedAt: Date? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.vehicleId = vehicleId
        self.title = title
        self.description = description
        self.reminderType = reminderType
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    mutating func toggleCompletion() {
        isCompleted.toggle()
        completedAt = isCompleted ? Date() : nil
        updatedAt = Date()
    }
}

