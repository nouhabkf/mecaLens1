// File: FaultAIService.swift
//
//  FaultAIService.swift
//  mecaLens1
//
//  Service stub pour l'analyse IA des pannes

import Foundation

@MainActor
class FaultAIService {
    static let shared = FaultAIService()
    
    private init() {}
    
    // MARK: - Analyze Fault with AI
    func analyzeFault(
        context: FaultContext,
        completion: @escaping (Result<[PossibleCause], Error>) -> Void
    ) {
        // Stub pour POST /analyze-fault
        // En production, remplacer par un vrai appel API
        
        // Simuler un délai réseau
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            // Pour l'instant, utiliser le moteur local comme fallback
            Task {
                let engine = FaultEngine()
                let causes = await engine.analyzeFault(context: context)
                completion(.success(causes))
            }
        }
    }
    
    // MARK: - Backend Integration Stub
    func callBackendAnalyzeFault(
        context: FaultContext,
        completion: @escaping (Result<[PossibleCause], Error>) -> Void
    ) {
        // Stub pour POST /analyze-fault
        // En production, remplacer par :
        /*
        let url = URL(string: "https://api.mecalens.com/analyze-fault")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "symptom": context.symptom.rawValue,
            "speed": context.speed ?? 0,
            "rpm": context.rpm ?? 0,
            "load": context.load ?? "",
            "temperature": context.temperature ?? "",
            "additionalNotes": context.additionalNotes ?? ""
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(NSError(domain: "FaultAIService", code: -1)))
                return
            }
            
            // Parser la réponse JSON
            do {
                let decoder = JSONDecoder()
                let causes = try decoder.decode([PossibleCause].self, from: data)
                completion(.success(causes))
            } catch {
                completion(.failure(error))
            }
        }.resume()
        */
        
        // Fallback local
        Task {
            let engine = FaultEngine()
            let causes = await engine.analyzeFault(context: context)
            completion(.success(causes))
        }
    }
}

