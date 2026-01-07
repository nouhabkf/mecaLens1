// File: MaintenancePlan.swift
//
//  MaintenancePlan.swift
//  mecaLens1
//
//  Plan d'entretien personnalisé pour un véhicule

import Foundation

struct MaintenancePlan: Codable {
    let vehicleId: UUID
    var tasks: [MaintenanceTask]
    var createdAt: Date
    var updatedAt: Date
    
    init(vehicleId: UUID, tasks: [MaintenanceTask] = []) {
        self.vehicleId = vehicleId
        self.tasks = tasks
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    mutating func updateTask(_ task: MaintenanceTask) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
            updatedAt = Date()
        }
    }
    
    mutating func addTask(_ task: MaintenanceTask) {
        tasks.append(task)
        updatedAt = Date()
    }
    
    mutating func removeTask(_ taskId: UUID) {
        tasks.removeAll { $0.id == taskId }
        updatedAt = Date()
    }
}

