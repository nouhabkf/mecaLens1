// File: NotificationManager.swift
//
//  NotificationManager.swift
//  mecaLens1
//
//  Gestionnaire de notifications pour les rappels d'entretien

import Foundation
import UserNotifications

@MainActor
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    private init() {}
    
    // MARK: - Request Authorization
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .sound, .badge]
            )
            return granted
        } catch {
            print("Notification authorization error: \(error)")
            return false
        }
    }
    
    // MARK: - Schedule Notification by Date
    func scheduleNotification(
        for task: MaintenanceTask,
        vehicle: Vehicle,
        date: Date,
        identifier: String
    ) {
        let content = UNMutableNotificationContent()
        content.title = "Rappel d'entretien"
        content.body = "\(task.title) pour \(vehicle.displayName)"
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "MAINTENANCE_REMINDER"
        
        // User Info
        content.userInfo = [
            "vehicleId": vehicle.id.uuidString,
            "taskId": task.id.uuidString,
            "type": "maintenance"
        ]
        
        // Trigger
        let dateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    // MARK: - Schedule Notification by Mileage
    func scheduleMileageNotification(
        for task: MaintenanceTask,
        vehicle: Vehicle,
        targetMileage: Int,
        identifier: String
    ) {
        // Pour les notifications basées sur le kilométrage, on planifie une notification
        // quelques kilomètres avant (ex: 500 km avant)
        let reminderMileage = max(0, targetMileage - 500)
        
        // On ne peut pas vraiment déclencher une notification basée sur le kilométrage
        // sans un système de suivi en temps réel. On planifie donc une notification
        // pour une date estimée basée sur la moyenne de kilométrage mensuel
        let estimatedDate = estimateDateForMileage(vehicle: vehicle, targetMileage: reminderMileage)
        
        scheduleNotification(for: task, vehicle: vehicle, date: estimatedDate, identifier: identifier)
    }
    
    // MARK: - Cancel Notification
    func cancelNotification(identifier: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
    
    // MARK: - Cancel All for Vehicle
    func cancelAllNotifications(for vehicleId: UUID) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let identifiers = requests
                .filter { request in
                    if let vehicleIdString = request.content.userInfo["vehicleId"] as? String {
                        return vehicleIdString == vehicleId.uuidString
                    }
                    return false
                }
                .map { $0.identifier }
            
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
        }
    }
    
    // MARK: - Helper
    private func estimateDateForMileage(vehicle: Vehicle, targetMileage: Int) -> Date {
        let currentMileage = vehicle.currentMileage
        let mileageDifference = targetMileage - currentMileage
        
        // Estimation : 1000 km par mois en moyenne
        let estimatedMonths = Double(mileageDifference) / 1000.0
        let calendar = Calendar.current
        
        return calendar.date(byAdding: .month, value: Int(estimatedMonths), to: Date()) ?? Date()
    }
}

