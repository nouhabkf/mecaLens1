// File: MaintenancePersistence.swift
//
//  MaintenancePersistence.swift
//  mecaLens1
//
//  Persistance des données d'entretien (JSON + Files)

import Foundation

@MainActor
class MaintenancePersistence: ObservableObject {
    static let shared = MaintenancePersistence()
    
    private let vehiclesFileName = "vehicles.json"
    private let entriesFileName = "maintenance_entries.json"
    private let remindersFileName = "reminders.json"
    
    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private init() {}
    
    // MARK: - Vehicles
    func saveVehicles(_ vehicles: [Vehicle]) {
        let url = documentsURL.appendingPathComponent(vehiclesFileName)
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(vehicles)
            try data.write(to: url)
        } catch {
            print("Error saving vehicles: \(error)")
        }
    }
    
    func loadVehicles() -> [Vehicle] {
        let url = documentsURL.appendingPathComponent(vehiclesFileName)
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([Vehicle].self, from: data)
        } catch {
            print("Error loading vehicles: \(error)")
            return []
        }
    }
    
    // MARK: - Maintenance Entries (Journal)
    func saveEntries(_ entries: [MaintenanceEntry]) {
        let url = documentsURL.appendingPathComponent(entriesFileName)
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(entries)
            try data.write(to: url)
        } catch {
            print("Error saving entries: \(error)")
        }
    }
    
    func loadEntries() -> [MaintenanceEntry] {
        let url = documentsURL.appendingPathComponent(entriesFileName)
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([MaintenanceEntry].self, from: data)
        } catch {
            print("Error loading entries: \(error)")
            return []
        }
    }
    
    // MARK: - Reminders
    func saveReminders(_ reminders: [Reminder]) {
        let url = documentsURL.appendingPathComponent(remindersFileName)
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(reminders)
            try data.write(to: url)
        } catch {
            print("Error saving reminders: \(error)")
        }
    }
    
    func loadReminders() -> [Reminder] {
        let url = documentsURL.appendingPathComponent(remindersFileName)
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([Reminder].self, from: data)
        } catch {
            print("Error loading reminders: \(error)")
            return []
        }
    }
}

