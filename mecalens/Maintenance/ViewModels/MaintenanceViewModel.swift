//
//  MaintenanceViewModel.swift
//  mecaLens1
//
//  ViewModel pour le carnet d'entretien (journal chronologique)
//

import Foundation
import SwiftUI

@MainActor
class MaintenanceViewModel: ObservableObject {
    @Published var vehicles: [Vehicle] = []
    @Published var entries: [MaintenanceEntry] = [] // Journal chronologique
    @Published var reminders: [Reminder] = [] // Rappels/TODO
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let persistence = MaintenancePersistence.shared
    private let assistantService = MaintenanceAssistantService.shared
    
    init() {
        loadData()
        // Load mock data if empty
        if vehicles.isEmpty {
            loadMockData()
        }
    }
    
    // MARK: - Data Loading
    func loadData() {
        do {
            vehicles = persistence.loadVehicles()
            entries = persistence.loadEntries()
            reminders = persistence.loadReminders()
        } catch {
            print("[MaintenanceViewModel] Error loading data: \(error)")
            vehicles = []
            entries = []
            reminders = []
        }
    }
    
    func saveData() {
        do {
            persistence.saveVehicles(vehicles)
            persistence.saveEntries(entries)
            persistence.saveReminders(reminders)
        } catch {
            print("[MaintenanceViewModel] Error saving data: \(error)")
        }
    }
    
    // MARK: - Vehicle Management
    func addVehicle(_ vehicle: Vehicle) {
        vehicles.append(vehicle)
        // ❌ AUCUN plan automatique - l'utilisateur crée ses propres entrées
        saveData()
    }
    
    func updateVehicle(_ vehicle: Vehicle) {
        if let index = vehicles.firstIndex(where: { $0.id == vehicle.id }) {
            vehicles[index] = vehicle
            saveData()
        }
    }
    
    func deleteVehicle(_ vehicle: Vehicle) {
        vehicles.removeAll { $0.id == vehicle.id }
        entries.removeAll { $0.vehicleId == vehicle.id }
        saveData()
    }
    
    // MARK: - Maintenance Entries (Journal)
    func addEntry(_ entry: MaintenanceEntry) {
        entries.append(entry)
        saveData()
    }
    
    func updateEntry(_ entry: MaintenanceEntry) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[index] = entry
            saveData()
        }
    }
    
    func deleteEntry(_ entry: MaintenanceEntry) {
        entries.removeAll { $0.id == entry.id }
        saveData()
    }
    
    func getEntries(for vehicleId: UUID) -> [MaintenanceEntry] {
        return entries.filter { $0.vehicleId == vehicleId }
            .sorted { $0.date > $1.date } // Plus récent en premier
    }
    
    func getEntriesByStatus(for vehicleId: UUID, status: EntryStatus) -> [MaintenanceEntry] {
        return getEntries(for: vehicleId).filter { $0.status == status }
    }
    
    func getEntriesByType(for vehicleId: UUID, type: EntryType) -> [MaintenanceEntry] {
        return getEntries(for: vehicleId).filter { $0.entryType == type }
    }
    
    // MARK: - AI Assistance
    func requestSuggestions(for entry: MaintenanceEntry) async -> AISuggestions? {
        guard let vehicle = vehicles.first(where: { $0.id == entry.vehicleId }) else {
            return nil
        }
        return await assistantService.generateSuggestions(for: entry, vehicle: vehicle)
    }
    
    func reformulateNotes(_ notes: String) async -> String? {
        return await assistantService.reformulateNotes(notes)
    }
    
    func checkInconsistencies(for vehicleId: UUID) -> [String] {
        let vehicleEntries = getEntries(for: vehicleId)
        guard let vehicle = vehicles.first(where: { $0.id == vehicleId }) else {
            return []
        }
        return assistantService.checkInconsistencies(entries: vehicleEntries, vehicle: vehicle)
    }
    
    // MARK: - Export
    func exportPDF(for vehicle: Vehicle) -> URL? {
        let vehicleEntries = getEntries(for: vehicle.id)
        return PDFExporter.generateMaintenanceReport(
            vehicle: vehicle,
            entries: vehicleEntries
        )
    }
    
    // MARK: - Reminders Management
    func addReminder(_ reminder: Reminder) {
        reminders.append(reminder)
        saveData()
    }
    
    func updateReminder(_ reminder: Reminder) {
        if let index = reminders.firstIndex(where: { $0.id == reminder.id }) {
            reminders[index] = reminder
            saveData()
        }
    }
    
    func deleteReminder(_ reminder: Reminder) {
        reminders.removeAll { $0.id == reminder.id }
        saveData()
    }
    
    func toggleReminder(_ reminder: Reminder) {
        if let index = reminders.firstIndex(where: { $0.id == reminder.id }) {
            var updatedReminder = reminders[index]
            updatedReminder.toggleCompletion()
            reminders[index] = updatedReminder
            saveData()
        }
    }
    
    func getReminders(for vehicleId: UUID) -> [Reminder] {
        return reminders.filter { $0.vehicleId == vehicleId }
            .sorted { $0.createdAt > $1.createdAt }
    }
    
    func getActiveReminders(for vehicleId: UUID) -> [Reminder] {
        return getReminders(for: vehicleId).filter { !$0.isCompleted }
    }
    
    func getCompletedReminders(for vehicleId: UUID) -> [Reminder] {
        return getReminders(for: vehicleId).filter { $0.isCompleted }
    }
    
    // MARK: - Legacy Reminders (from MaintenanceEntry)
    func getUpcomingReminders(for vehicleId: UUID) -> [MaintenanceEntry] {
        let vehicleEntries = getEntries(for: vehicleId)
        let now = Date()
        let currentMileage = vehicles.first(where: { $0.id == vehicleId })?.currentMileage ?? 0
        
        return vehicleEntries.filter { entry in
            if let reminderDate = entry.reminderDate, reminderDate >= now {
                return true
            }
            if let reminderMileage = entry.reminderMileage, reminderMileage >= currentMileage {
                return true
            }
            return false
        }
    }
    
    // MARK: - Mock Data
    private func loadMockData() {
        let mockVehicles = MockDataProvider.mockVehicles
        vehicles = mockVehicles
        
        // Convertir les anciens records en nouvelles entrées
        let mockRecords = MockDataProvider.mockRecords
        for record in mockRecords {
            // Vérifier que le véhicule existe
            guard vehicles.contains(where: { $0.id == record.vehicleId }) else {
                continue
            }
            
            let entry = MaintenanceEntry(
                vehicleId: record.vehicleId,
                date: record.performedAt,
                mileage: record.mileage,
                entryType: .maintenance,
                title: "Entretien effectué",
                notes: record.notes ?? "",
                photos: record.photos,
                cost: record.cost,
                mechanicName: record.mechanicName,
                status: .completed
            )
            entries.append(entry)
        }
        
        saveData()
    }
}
