// File: Vehicle.swift
//
//  Vehicle.swift
//  mecaLens1
//
//  Modèle de données pour un véhicule

import Foundation
import SwiftUI

struct Vehicle: Identifiable, Codable, Hashable {
    let id: UUID
    var brand: String
    var model: String
    var year: Int
    var engineType: String? // Motorisation (ex: "2.0 TDI", "1.6 HDI", "340d")
    var initialMileage: Int
    var currentMileage: Int
    var licensePlate: String?
    var photoData: Data?
    var createdAt: Date
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        brand: String,
        model: String,
        year: Int,
        engineType: String? = nil,
        initialMileage: Int,
        currentMileage: Int? = nil,
        licensePlate: String? = nil,
        photoData: Data? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.brand = brand
        self.model = model
        self.year = year
        self.engineType = engineType
        self.initialMileage = initialMileage
        self.currentMileage = currentMileage ?? initialMileage
        self.licensePlate = licensePlate
        self.photoData = photoData
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    var displayName: String {
        "\(brand) \(model) (\(year))"
    }
    
    var totalMileage: Int {
        currentMileage - initialMileage
    }
    
    var photo: UIImage? {
        guard let photoData = photoData else { return nil }
        return UIImage(data: photoData)
    }
}

// MARK: - Maintenance Task
struct MaintenanceTask: Identifiable, Codable {
    let id: UUID
    var title: String
    var description: String
    var frequencyKm: Int? // Fréquence en kilomètres
    var frequencyMonths: Int? // Fréquence en mois
    var estimatedDuration: Int // Durée estimée en minutes
    var partIds: [String] // IDs des pièces concernées dans la bibliothèque
    var checklist: [ChecklistItem]
    var priority: Priority
    var category: TaskCategory
    var lastPerformedAt: Date?
    var lastPerformedMileage: Int?
    var nextDueDate: Date?
    var nextDueMileage: Int?
    
    enum Priority: String, Codable, CaseIterable {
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
    
    enum TaskCategory: String, Codable, CaseIterable {
        case oil = "Vidange"
        case filters = "Filtres"
        case tires = "Pneus"
        case belts = "Courroies"
        case sparkPlugs = "Bougies"
        case battery = "Batterie"
        case brakes = "Freins"
        case cooling = "Refroidissement"
        case other = "Autre"
        
        var icon: String {
            switch self {
            case .oil: return "drop.fill"
            case .filters: return "wind"
            case .tires: return "circle.fill"
            case .belts: return "arrow.triangle.2.circlepath"
            case .sparkPlugs: return "bolt.fill"
            case .battery: return "battery.100"
            case .brakes: return "exclamationmark.triangle.fill"
            case .cooling: return "thermometer"
            case .other: return "wrench.and.screwdriver.fill"
            }
        }
    }
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        frequencyKm: Int? = nil,
        frequencyMonths: Int? = nil,
        estimatedDuration: Int,
        partIds: [String] = [],
        checklist: [ChecklistItem] = [],
        priority: Priority = .medium,
        category: TaskCategory
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.frequencyKm = frequencyKm
        self.frequencyMonths = frequencyMonths
        self.estimatedDuration = estimatedDuration
        self.partIds = partIds
        self.checklist = checklist
        self.priority = priority
        self.category = category
    }
    
    var isOverdue: Bool {
        guard let nextDueDate = nextDueDate else { return false }
        return Date() > nextDueDate
    }
    
    var isDueSoon: Bool {
        guard let nextDueDate = nextDueDate else { return false }
        let daysUntilDue = Calendar.current.dateComponents([.day], from: Date(), to: nextDueDate).day ?? 0
        return daysUntilDue <= 30 && daysUntilDue >= 0
    }
}

// MARK: - Checklist Item
struct ChecklistItem: Identifiable, Codable {
    let id: UUID
    var title: String
    var isCompleted: Bool
    
    init(id: UUID = UUID(), title: String, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
    }
}

// MARK: - Maintenance Record
struct MaintenanceRecord: Identifiable, Codable {
    let id: UUID
    let vehicleId: UUID
    let taskId: UUID
    var performedAt: Date
    var mileage: Int
    var cost: Double?
    var notes: String?
    var photos: [Data] // Photos des pièces remplacées
    var mechanicName: String?
    
    init(
        id: UUID = UUID(),
        vehicleId: UUID,
        taskId: UUID,
        performedAt: Date = Date(),
        mileage: Int,
        cost: Double? = nil,
        notes: String? = nil,
        photos: [Data] = [],
        mechanicName: String? = nil
    ) {
        self.id = id
        self.vehicleId = vehicleId
        self.taskId = taskId
        self.performedAt = performedAt
        self.mileage = mileage
        self.cost = cost
        self.notes = notes
        self.photos = photos
        self.mechanicName = mechanicName
    }
    
    var photoImages: [UIImage] {
        photos.compactMap { UIImage(data: $0) }
    }
}

