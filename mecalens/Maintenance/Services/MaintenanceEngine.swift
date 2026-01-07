// File: MaintenanceEngine.swift
//
//  MaintenanceEngine.swift
//  mecaLens1
//
//  Moteur de génération de plans d'entretien personnalisés

import Foundation

@MainActor
class MaintenanceEngine: ObservableObject {
    
    // MARK: - Generate Maintenance Plan
    func generateMaintenancePlan(for vehicle: Vehicle) -> MaintenancePlan {
        var tasks: [MaintenanceTask] = []
        
        // Pour un débutant, on commence avec les tâches essentielles seulement
        // Plus réaliste : un nouveau véhicule n'a pas besoin de toutes les tâches immédiatement
        
        // Vidange moteur (essentiel)
        tasks.append(createOilChangeTask(for: vehicle))
        
        // Filtre à huile (fait avec la vidange)
        tasks.append(createOilFilterTask(for: vehicle))
        
        // Filtre à air (important mais pas urgent pour un débutant)
        tasks.append(createAirFilterTask(for: vehicle))
        
        // Vérification pression pneus (simple et important)
        tasks.append(createTirePressureCheckTask(for: vehicle))
        
        // Inspection freins (sécurité - important)
        tasks.append(createBrakeInspectionTask(for: vehicle))
        
        // Les autres tâches seront ajoutées progressivement selon le kilométrage
        // Rotation pneus (seulement après 10k km)
        if vehicle.currentMileage >= 10000 {
            tasks.append(createTireRotationTask(for: vehicle))
        }
        
        // Filtre d'habitacle (moins prioritaire pour un débutant)
        if vehicle.currentMileage >= 15000 {
            tasks.append(createCabinFilterTask(for: vehicle))
        }
        
        // Batterie (vérification simple)
        tasks.append(createBatteryCheckTask(for: vehicle))
        
        // Les tâches suivantes ne sont nécessaires qu'après plus de kilométrage
        // Courroies (après 60k km)
        if vehicle.currentMileage >= 50000 {
            tasks.append(createBeltInspectionTask(for: vehicle))
        }
        
        // Bougies (après 60k km pour diesel, pas nécessaire pour un débutant)
        if vehicle.currentMileage >= 60000 && !vehicle.model.lowercased().contains("d") {
            tasks.append(createSparkPlugsTask(for: vehicle))
        }
        
        // Refroidissement (après 30k km)
        if vehicle.currentMileage >= 25000 {
            tasks.append(createCoolingSystemTask(for: vehicle))
        }
        
        // Calculer les dates d'échéance initiales
        for i in 0..<tasks.count {
            tasks[i].nextDueDate = calculateNextDueDate(for: tasks[i], vehicle: vehicle)
            tasks[i].nextDueMileage = calculateNextDueMileage(for: tasks[i], vehicle: vehicle)
        }
        
        return MaintenancePlan(vehicleId: vehicle.id, tasks: tasks)
    }
    
    // MARK: - Task Creators
    private func createOilChangeTask(for vehicle: Vehicle) -> MaintenanceTask {
        MaintenanceTask(
            title: "Vidange moteur",
            description: "Remplacement de l'huile moteur et du filtre à huile. L'huile moteur lubrifie les pièces en mouvement et évite l'usure prématurée.",
            frequencyKm: 10000,
            frequencyMonths: 12,
            estimatedDuration: 60,
            partIds: ["huile-moteur", "filtre-huile"],
            checklist: [
                ChecklistItem(title: "Vérifier le niveau d'huile actuel"),
                ChecklistItem(title: "Drainer l'huile usée"),
                ChecklistItem(title: "Remplacer le filtre à huile"),
                ChecklistItem(title: "Ajouter la nouvelle huile"),
                ChecklistItem(title: "Vérifier le niveau final"),
                ChecklistItem(title: "Vérifier l'absence de fuites")
            ],
            priority: .high,
            category: .oil
        )
    }
    
    private func createOilFilterTask(for vehicle: Vehicle) -> MaintenanceTask {
        MaintenanceTask(
            title: "Filtre à huile",
            description: "Le filtre à huile retient les impuretés et prolonge la vie de l'huile moteur.",
            frequencyKm: 10000,
            frequencyMonths: 12,
            estimatedDuration: 30,
            partIds: ["filtre-huile"],
            checklist: [
                ChecklistItem(title: "Localiser le filtre à huile"),
                ChecklistItem(title: "Déposer l'ancien filtre"),
                ChecklistItem(title: "Nettoyer le support"),
                ChecklistItem(title: "Installer le nouveau filtre"),
                ChecklistItem(title: "Vérifier l'étanchéité")
            ],
            priority: .high,
            category: .filters
        )
    }
    
    private func createAirFilterTask(for vehicle: Vehicle) -> MaintenanceTask {
        MaintenanceTask(
            title: "Filtre à air",
            description: "Le filtre à air protège le moteur des particules et améliore les performances.",
            frequencyKm: 20000,
            frequencyMonths: 24,
            estimatedDuration: 20,
            partIds: ["filtre-air"],
            checklist: [
                ChecklistItem(title: "Ouvrir le boîtier du filtre"),
                ChecklistItem(title: "Retirer l'ancien filtre"),
                ChecklistItem(title: "Nettoyer le boîtier"),
                ChecklistItem(title: "Installer le nouveau filtre"),
                ChecklistItem(title: "Fermer et sécuriser le boîtier")
            ],
            priority: .medium,
            category: .filters
        )
    }
    
    private func createCabinFilterTask(for vehicle: Vehicle) -> MaintenanceTask {
        MaintenanceTask(
            title: "Filtre d'habitacle",
            description: "Le filtre d'habitacle améliore la qualité de l'air dans l'habitacle.",
            frequencyKm: 15000,
            frequencyMonths: 12,
            estimatedDuration: 15,
            partIds: ["filtre-habitacle"],
            checklist: [
                ChecklistItem(title: "Localiser le filtre d'habitacle"),
                ChecklistItem(title: "Retirer l'ancien filtre"),
                ChecklistItem(title: "Nettoyer le logement"),
                ChecklistItem(title: "Installer le nouveau filtre")
            ],
            priority: .low,
            category: .filters
        )
    }
    
    private func createTireRotationTask(for vehicle: Vehicle) -> MaintenanceTask {
        MaintenanceTask(
            title: "Rotation des pneus",
            description: "La rotation des pneus assure une usure uniforme et prolonge leur durée de vie.",
            frequencyKm: 10000,
            frequencyMonths: 6,
            estimatedDuration: 45,
            partIds: ["pneus"],
            checklist: [
                ChecklistItem(title: "Vérifier l'usure des pneus"),
                ChecklistItem(title: "Déposer les pneus"),
                ChecklistItem(title: "Effectuer la rotation (avant/arrière)"),
                ChecklistItem(title: "Remonter et serrer les écrous"),
                ChecklistItem(title: "Vérifier la pression")
            ],
            priority: .medium,
            category: .tires
        )
    }
    
    private func createTirePressureCheckTask(for vehicle: Vehicle) -> MaintenanceTask {
        MaintenanceTask(
            title: "Vérification pression pneus",
            description: "Une pression correcte améliore la sécurité, l'économie de carburant et l'usure.",
            frequencyKm: 5000,
            frequencyMonths: 1,
            estimatedDuration: 10,
            partIds: [],
            checklist: [
                ChecklistItem(title: "Vérifier la pression recommandée"),
                ChecklistItem(title: "Contrôler chaque pneu"),
                ChecklistItem(title: "Ajuster si nécessaire"),
                ChecklistItem(title: "Vérifier la valve")
            ],
            priority: .medium,
            category: .tires
        )
    }
    
    private func createBeltInspectionTask(for vehicle: Vehicle) -> MaintenanceTask {
        MaintenanceTask(
            title: "Inspection courroies",
            description: "Les courroies transmettent la puissance aux accessoires. Une rupture peut causer une panne.",
            frequencyKm: 60000,
            frequencyMonths: 48,
            estimatedDuration: 30,
            partIds: ["courroie-distribution", "courroie-accessoires"],
            checklist: [
                ChecklistItem(title: "Inspecter visuellement les courroies"),
                ChecklistItem(title: "Vérifier les fissures et l'usure"),
                ChecklistItem(title: "Vérifier la tension"),
                ChecklistItem(title: "Vérifier les poulies"),
                ChecklistItem(title: "Remplacer si nécessaire")
            ],
            priority: .high,
            category: .belts
        )
    }
    
    private func createSparkPlugsTask(for vehicle: Vehicle) -> MaintenanceTask {
        MaintenanceTask(
            title: "Bougies d'allumage",
            description: "Les bougies créent l'étincelle nécessaire à la combustion. Des bougies usées réduisent les performances.",
            frequencyKm: calculateSparkPlugInterval(for: vehicle),
            frequencyMonths: 48,
            estimatedDuration: 90,
            partIds: ["bougies-allumage"],
            checklist: [
                ChecklistItem(title: "Déconnecter les fils de bougies"),
                ChecklistItem(title: "Déposer les anciennes bougies"),
                ChecklistItem(title: "Vérifier l'écartement"),
                ChecklistItem(title: "Installer les nouvelles bougies"),
                ChecklistItem(title: "Raccorder les fils"),
                ChecklistItem(title: "Vérifier le fonctionnement")
            ],
            priority: .medium,
            category: .sparkPlugs
        )
    }
    
    private func createBatteryCheckTask(for vehicle: Vehicle) -> MaintenanceTask {
        MaintenanceTask(
            title: "Contrôle batterie",
            description: "La batterie fournit l'énergie pour démarrer et alimenter les accessoires électriques.",
            frequencyKm: nil,
            frequencyMonths: 6,
            estimatedDuration: 15,
            partIds: ["batterie"],
            checklist: [
                ChecklistItem(title: "Vérifier la tension de la batterie"),
                ChecklistItem(title: "Inspecter les bornes (corrosion)"),
                ChecklistItem(title: "Vérifier le niveau d'électrolyte"),
                ChecklistItem(title: "Tester la charge"),
                ChecklistItem(title: "Nettoyer les bornes si nécessaire")
            ],
            priority: .medium,
            category: .battery
        )
    }
    
    private func createBrakeInspectionTask(for vehicle: Vehicle) -> MaintenanceTask {
        MaintenanceTask(
            title: "Inspection freins",
            description: "Les freins sont essentiels à la sécurité. Une inspection régulière prévient les défaillances.",
            frequencyKm: 20000,
            frequencyMonths: 12,
            estimatedDuration: 60,
            partIds: ["plaquettes-freins", "disques-freins", "liquide-freins"],
            checklist: [
                ChecklistItem(title: "Inspecter les plaquettes de frein"),
                ChecklistItem(title: "Vérifier l'épaisseur des disques"),
                ChecklistItem(title: "Contrôler le niveau de liquide"),
                ChecklistItem(title: "Vérifier les flexibles"),
                ChecklistItem(title: "Tester le frein de stationnement"),
                ChecklistItem(title: "Remplacer si nécessaire")
            ],
            priority: .critical,
            category: .brakes
        )
    }
    
    private func createCoolingSystemTask(for vehicle: Vehicle) -> MaintenanceTask {
        MaintenanceTask(
            title: "Système de refroidissement",
            description: "Le système de refroidissement maintient la température du moteur. Un dysfonctionnement peut causer une surchauffe.",
            frequencyKm: 30000,
            frequencyMonths: 24,
            estimatedDuration: 45,
            partIds: ["liquide-refroidissement", "radiateur", "thermostat"],
            checklist: [
                ChecklistItem(title: "Vérifier le niveau de liquide"),
                ChecklistItem(title: "Inspecter le radiateur"),
                ChecklistItem(title: "Vérifier les durites"),
                ChecklistItem(title: "Tester le thermostat"),
                ChecklistItem(title: "Remplacer le liquide si nécessaire")
            ],
            priority: .high,
            category: .cooling
        )
    }
    
    // MARK: - Helper Methods
    private func calculateNextDueDate(for task: MaintenanceTask, vehicle: Vehicle) -> Date? {
        guard let frequencyMonths = task.frequencyMonths else { return nil }
        let calendar = Calendar.current
        return calendar.date(byAdding: .month, value: frequencyMonths, to: Date())
    }
    
    private func calculateNextDueMileage(for task: MaintenanceTask, vehicle: Vehicle) -> Int? {
        guard let frequencyKm = task.frequencyKm else { return nil }
        return vehicle.currentMileage + frequencyKm
    }
    
    private func calculateSparkPlugInterval(for vehicle: Vehicle) -> Int {
        // Bougies classiques : 30k km, Iridium : 100k km
        // Simplification : 60k km par défaut
        return 60000
    }
}

