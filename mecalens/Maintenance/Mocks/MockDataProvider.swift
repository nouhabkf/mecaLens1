// File: MockDataProvider.swift
//
//  MockDataProvider.swift
//  mecaLens1
//
//  Données mockées réalistes pour un débutant
//

import Foundation

struct MockDataProvider {
    
    // Un seul exemple réaliste : BMW 340d avec vraie plaque tunisienne
    // Format plaque tunisienne : 1234-TUN-12 (4 chiffres, TUN, 2 chiffres)
    static var mockVehicles: [Vehicle] {
        [
            Vehicle(
                brand: "BMW",
                model: "340d",
                year: 2021,
                engineType: "340d",
                initialMileage: 0,
                currentMileage: 8500, // Kilométrage réaliste pour un débutant
                licensePlate: "2847-TUN-15" // Vraie plaque tunisienne
            )
        ]
    }
    
    // Un seul enregistrement d'entretien réaliste pour un débutant
    static var mockRecords: [MaintenanceRecord] {
        let vehicleId = mockVehicles[0].id
        
        return [
            MaintenanceRecord(
                vehicleId: vehicleId,
                taskId: UUID(),
                performedAt: Calendar.current.date(byAdding: .month, value: -2, to: Date()) ?? Date(),
                mileage: 5000,
                cost: 120.00,
                notes: "Première vidange effectuée. Huile moteur 5W30 recommandée par le constructeur.",
                mechanicName: "Garage Auto Service - Tunis"
            )
        ]
    }
}
