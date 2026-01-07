// File: FakeAIService.swift
//
//  FakeAIService.swift
//  mecaLens1
//
//  Service stub pour générer des descriptions pédagogiques via IA

import Foundation

@MainActor
class FakeAIService {
    static let shared = FakeAIService()
    
    private init() {}
    
    // MARK: - Generate Maintenance Plan Description
    func generateMaintenancePlanDescription(
        for vehicle: Vehicle,
        task: MaintenanceTask
    ) async -> String {
        // Simuler un délai d'appel API
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 secondes
        
        // Stub pour l'appel backend POST /generate-maintenance-plan
        // En production, remplacer par un vrai appel API
        
        return generateLocalDescription(for: vehicle, task: task)
    }
    
    // MARK: - Local Fallback Description
    private func generateLocalDescription(
        for vehicle: Vehicle,
        task: MaintenanceTask
    ) -> String {
        let baseDescription = task.description
        
        // Enrichir avec des informations pédagogiques selon le type de tâche
        switch task.category {
        case .oil:
            return """
            \(baseDescription)
            
            💡 Pourquoi c'est important ?
            L'huile moteur joue un rôle crucial dans la protection de votre moteur. Elle réduit les frottements entre les pièces en mouvement, évacue la chaleur et nettoie les impuretés. Une vidange régulière prévient l'usure prématurée et maintient les performances optimales de votre \(vehicle.brand) \(vehicle.model).
            
            ⚠️ Conséquences d'un retard :
            - Usure accélérée des pièces moteur
            - Consommation de carburant augmentée
            - Risque de surchauffe
            - Réduction de la durée de vie du moteur
            """
            
        case .filters:
            return """
            \(baseDescription)
            
            💡 Pourquoi c'est important ?
            Les filtres protègent votre moteur et votre habitacle des particules nocives. Un filtre encrassé réduit l'efficacité du système et peut causer des problèmes de performance.
            
            ⚠️ Conséquences d'un retard :
            - Réduction des performances moteur
            - Augmentation de la consommation
            - Dégradation de la qualité de l'air dans l'habitacle
            """
            
        case .tires:
            return """
            \(baseDescription)
            
            💡 Pourquoi c'est important ?
            Les pneus sont votre seul point de contact avec la route. Une rotation régulière assure une usure uniforme, améliore la sécurité et prolonge leur durée de vie.
            
            ⚠️ Conséquences d'un retard :
            - Usure irrégulière des pneus
            - Réduction de l'adhérence
            - Augmentation du risque d'aquaplaning
            - Coûts de remplacement prématurés
            """
            
        case .brakes:
            return """
            \(baseDescription)
            
            💡 Pourquoi c'est important ?
            Les freins sont essentiels à votre sécurité. Une inspection régulière permet de détecter l'usure avant qu'elle ne devienne critique et de maintenir une distance de freinage optimale.
            
            ⚠️ Conséquences d'un retard :
            - Distance de freinage augmentée
            - Risque d'accident
            - Dommages aux disques de frein
            - Coûts de réparation élevés
            """
            
        case .battery:
            return """
            \(baseDescription)
            
            💡 Pourquoi c'est important ?
            La batterie fournit l'énergie nécessaire au démarrage et alimente tous les systèmes électriques. Un contrôle régulier prévient les pannes inattendues.
            
            ⚠️ Conséquences d'un retard :
            - Panne de démarrage
            - Problèmes électriques
            - Dommages à l'alternateur
            """
            
        case .cooling:
            return """
            \(baseDescription)
            
            💡 Pourquoi c'est important ?
            Le système de refroidissement maintient la température du moteur dans une plage optimale. Un dysfonctionnement peut causer une surchauffe et des dommages graves au moteur.
            
            ⚠️ Conséquences d'un retard :
            - Surchauffe du moteur
            - Dommages au joint de culasse
            - Coûts de réparation majeurs
            """
            
        default:
            return baseDescription
        }
    }
    
    // MARK: - Backend Integration Stub
    func callBackendGenerateMaintenancePlan(
        vehicle: Vehicle,
        completion: @escaping (Result<[MaintenanceTask], Error>) -> Void
    ) {
        // Stub pour POST /generate-maintenance-plan
        // En production, remplacer par :
        /*
        let url = URL(string: "https://api.mecalens.com/generate-maintenance-plan")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "brand": vehicle.brand,
            "model": vehicle.model,
            "year": vehicle.year,
            "mileage": vehicle.currentMileage
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            // Traiter la réponse
        }.resume()
        */
        
        // Pour l'instant, retourner un résultat vide
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            completion(.success([]))
        }
    }
}

