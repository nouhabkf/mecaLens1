//
//  MaintenanceAssistantService.swift
//  mecaLens1
//
//  Service d'assistance IA pour le carnet d'entretien
//  ⚠️ ASSISTANCE UNIQUEMENT - Ne décide jamais, ne fait que suggérer
//

import Foundation

@MainActor
class MaintenanceAssistantService: ObservableObject {
    static let shared = MaintenanceAssistantService()
    
    private init() {}
    
    private func getAPIKey() -> String? {
        Bundle.main.object(forInfoDictionaryKey: "GEMINI_API_KEY") as? String
    }
    
    private let model = "gemini-1.5-flash"
    private var apiURL: String {
        "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent"
    }
    
    // MARK: - Reformuler les notes utilisateur
    func reformulateNotes(_ notes: String) async -> String? {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            return nil
        }
        
        guard let url = URL(string: apiURL) else { return nil }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15.0
        
        let systemInstruction = """
        Tu es un assistant rédactionnel pour un carnet d'entretien automobile.
        
        RÔLE:
        - Reformuler les notes de l'utilisateur de manière claire et professionnelle
        - Garder le sens exact de ce que l'utilisateur a écrit
        - Améliorer la lisibilité sans changer le contenu
        - Utiliser un vocabulaire mécanique approprié mais accessible
        
        RÈGLES:
        - Ne jamais ajouter d'informations que l'utilisateur n'a pas mentionnées
        - Ne jamais faire de diagnostic ou de conclusion
        - Juste reformuler pour plus de clarté
        - Réponds UNIQUEMENT avec le texte reformulé, sans explication
        """
        
        let payload: [String: Any] = [
            "contents": [
                [
                    "role": "user",
                    "parts": [
                        ["text": "Reformule ces notes de manière claire et professionnelle :\n\n\(notes)"]
                    ]
                ]
            ],
            "systemInstruction": [
                "parts": [
                    ["text": systemInstruction]
                ]
            ],
            "generationConfig": [
                "temperature": 0.3,
                "maxOutputTokens": 500
            ]
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, _) = try await URLSession.shared.data(for: request)
            
            let decoder = JSONDecoder()
            let response = try decoder.decode(GeminiResponse.self, from: data)
            
            return response.candidates.first?.content.parts.first?.text.trimmingCharacters(in: .whitespacesAndNewlines)
        } catch {
            print("[MaintenanceAssistant] Erreur reformulation: \(error)")
            return nil
        }
    }
    
    // MARK: - Générer des suggestions d'assistance
    func generateSuggestions(for entry: MaintenanceEntry, vehicle: Vehicle) async -> AISuggestions? {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            return generateFallbackSuggestions(for: entry)
        }
        
        guard let url = URL(string: apiURL) else { return nil }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 20.0
        
        let systemInstruction = """
        Tu es un assistant mécanique qui AIDE mais ne DÉCIDE JAMAIS.
        
        RÔLE:
        - Suggérer des hypothèses POSSIBLES (pas des certitudes)
        - Proposer des questions à se poser
        - Indiquer des éléments à vérifier
        - Utiliser un vocabulaire accessible
        
        RÈGLES STRICTES:
        - Utilise TOUJOURS un langage hypothétique : "peut indiquer", "souvent lié à", "à vérifier"
        - JAMAIS de certitudes : "c'est forcément", "diagnostic confirmé", "c'est certainement"
        - Propose 3-5 hypothèses maximum
        - Propose 3-5 questions à se poser
        - Propose 3-5 éléments à vérifier
        - Sois bref et concret
        
        Format JSON:
        {
            "possibleCauses": ["Hypothèse 1", "Hypothèse 2"],
            "questionsToAsk": ["Question 1", "Question 2"],
            "thingsToCheck": ["Vérification 1", "Vérification 2"],
            "relatedParts": ["part-id-1", "part-id-2"]
        }
        
        Réponds UNIQUEMENT avec le JSON, sans texte supplémentaire.
        """
        
        let context = """
        Véhicule: \(vehicle.brand) \(vehicle.model) (\(vehicle.year))
        Kilométrage: \(vehicle.currentMileage) km
        Type d'entrée: \(entry.entryType.rawValue)
        Titre: \(entry.title)
        Notes: \(entry.notes)
        """
        
        let payload: [String: Any] = [
            "contents": [
                [
                    "role": "user",
                    "parts": [
                        ["text": "Génère des suggestions d'assistance pour cette entrée de carnet d'entretien :\n\n\(context)"]
                    ]
                ]
            ],
            "systemInstruction": [
                "parts": [
                    ["text": systemInstruction]
                ]
            ],
            "generationConfig": [
                "temperature": 0.6,
                "maxOutputTokens": 800
            ]
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, _) = try await URLSession.shared.data(for: request)
            
            let decoder = JSONDecoder()
            let response = try decoder.decode(GeminiResponse.self, from: data)
            
            guard let content = response.candidates.first?.content.parts.first?.text else {
                return generateFallbackSuggestions(for: entry)
            }
            
            // Nettoyer et parser JSON
            let cleaned = content
                .replacingOccurrences(of: "```json", with: "")
                .replacingOccurrences(of: "```", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            
            if let jsonData = cleaned.data(using: .utf8),
               let suggestions = try? decoder.decode(AISuggestions.self, from: jsonData) {
                return suggestions
            }
            
            return generateFallbackSuggestions(for: entry)
        } catch {
            print("[MaintenanceAssistant] Erreur suggestions: \(error)")
            return generateFallbackSuggestions(for: entry)
        }
    }
    
    // MARK: - Détecter incohérences (alerte discrète)
    func checkInconsistencies(entries: [MaintenanceEntry], vehicle: Vehicle) -> [String] {
        var inconsistencies: [String] = []
        
        // Vérifier kilométrage décroissant
        let sortedEntries = entries.sorted { $0.date < $1.date }
        for i in 1..<sortedEntries.count {
            if sortedEntries[i].mileage < sortedEntries[i-1].mileage {
                inconsistencies.append("Le kilométrage de l'entrée du \(formatDate(sortedEntries[i].date)) est inférieur à une entrée précédente. Vérifiez si c'est une erreur.")
            }
        }
        
        // Vérifier kilométrage futur
        for entry in entries {
            if entry.mileage > vehicle.currentMileage + 1000 {
                inconsistencies.append("L'entrée du \(formatDate(entry.date)) indique un kilométrage supérieur au kilométrage actuel du véhicule.")
            }
        }
        
        return inconsistencies
    }
    
    // MARK: - Fallback (sans IA)
    private func generateFallbackSuggestions(for entry: MaintenanceEntry) -> AISuggestions {
        var causes: [String] = []
        var questions: [String] = []
        var checks: [String] = []
        
        let lowerNotes = entry.notes.lowercased()
        
        // Suggestions basiques selon les mots-clés
        if lowerNotes.contains("bruit") || lowerNotes.contains("son") {
            causes.append("Peut indiquer un problème de roulement, de courroie ou de transmission")
            questions.append("Le bruit apparaît-il à certaines vitesses ou en permanence ?")
            checks.append("Vérifier les roulements, les courroies et les niveaux de liquides")
        }
        
        if lowerNotes.contains("fumée") || lowerNotes.contains("fumee") {
            causes.append("Peut être lié à la combustion, à une fuite d'huile ou au système de refroidissement")
            questions.append("Quelle est la couleur de la fumée ?")
            checks.append("Vérifier le niveau d'huile, le liquide de refroidissement et les durites")
        }
        
        if lowerNotes.contains("vibration") {
            causes.append("Souvent lié aux pneus, aux roues ou à la transmission")
            questions.append("Les vibrations apparaissent-elles à certaines vitesses ?")
            checks.append("Vérifier l'équilibrage des roues, les pneus et les cardans")
        }
        
        if lowerNotes.contains("voyant") || lowerNotes.contains("témoin") {
            causes.append("Peut indiquer un problème détecté par un capteur")
            questions.append("Quel voyant s'est allumé exactement ?")
            checks.append("Faire lire les codes d'erreur avec un outil de diagnostic")
        }
        
        // Suggestions génériques si rien de spécifique
        if causes.isEmpty {
            causes.append("À analyser selon le contexte")
            questions.append("Quand le problème apparaît-il ?")
            checks.append("Consulter un professionnel si le problème persiste")
        }
        
        return AISuggestions(
            possibleCauses: causes,
            questionsToAsk: questions,
            thingsToCheck: checks,
            relatedParts: []
        )
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

// MARK: - Gemini Response Model
struct GeminiResponse: Codable {
    let candidates: [GeminiCandidate]
    
    struct GeminiCandidate: Codable {
        let content: GeminiContent
        
        struct GeminiContent: Codable {
            let parts: [GeminiPart]
            
            struct GeminiPart: Codable {
                let text: String
            }
        }
    }
}

