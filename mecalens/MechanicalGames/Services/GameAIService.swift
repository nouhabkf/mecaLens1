//
//  GameAIService.swift
//  mecaLens1
//
//  Service IA pour les jeux mécaniques
//

import Foundation

@MainActor
class GameAIService: ObservableObject {
    static let shared = GameAIService()
    private init() {}
    
    private func getAPIKey() -> String? {
        Bundle.main.object(forInfoDictionaryKey: "DEEPSEEK_API_KEY") as? String
    }
    
    // MARK: - Engine Assembly Helper
    func getEngineAssemblyHint(
        currentPart: EnginePart,
        placedParts: [String],
        error: String?
    ) async -> String? {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            return generateLocalHint(for: currentPart, placedParts: placedParts, error: error)
        }
        
        let prompt = """
        Tu es un assistant mécanique expert. Un utilisateur assemble un moteur.
        
        Pièce à placer: \(currentPart.frenchName) (\(currentPart.name))
        Fonction: \(currentPart.function)
        Ordre d'assemblage: \(currentPart.assemblyOrder)
        
        Pièces déjà montées: \(placedParts.joined(separator: ", "))
        
        \(error != nil ? "Erreur: \(error!)" : "")
        
        Donne un indice court et pédagogique (max 2 phrases) pour aider l'utilisateur.
        Réponds UNIQUEMENT avec l'indice, sans explication supplémentaire.
        """
        
        return await callDeepSeekAPI(prompt: prompt) ?? generateLocalHint(for: currentPart, placedParts: placedParts, error: error)
    }
    
    // MARK: - Quiz Explanation
    func explainQuizAnswer(
        question: String,
        userAnswer: String,
        correctAnswer: String,
        isCorrect: Bool
    ) async -> String {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            return generateLocalExplanation(question: question, userAnswer: userAnswer, correctAnswer: correctAnswer, isCorrect: isCorrect)
        }
        
        let prompt = """
        Question: \(question)
        Réponse de l'utilisateur: \(userAnswer)
        Bonne réponse: \(correctAnswer)
        Correct: \(isCorrect ? "Oui" : "Non")
        
        Explique de manière pédagogique et courte (2-3 phrases max) :
        - Si c'est correct: pourquoi c'est la bonne réponse
        - Si c'est incorrect: pourquoi la réponse est fausse et pourquoi la bonne réponse est correcte
        """
        
        return await callDeepSeekAPI(prompt: prompt) ?? generateLocalExplanation(question: question, userAnswer: userAnswer, correctAnswer: correctAnswer, isCorrect: isCorrect)
    }
    
    // MARK: - Fault Diagnosis Dialogue
    func respondToDiagnosisQuestion(
        scenario: String,
        conversationHistory: [(String, String)], // (question, answer)
        currentQuestion: String
    ) async -> String {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            return generateLocalDiagnosisResponse(scenario: scenario, question: currentQuestion)
        }
        
        var history = ""
        for (question, answer) in conversationHistory {
            history += "Q: \(question)\nR: \(answer)\n\n"
        }
        
        let prompt = """
        Tu es un véhicule avec un problème mécanique. Réponds comme si tu étais le véhicule.
        
        Scénario: \(scenario)
        
        Historique de la conversation:
        \(history)
        
        Question actuelle de l'utilisateur: \(currentQuestion)
        
        Réponds comme un véhicule qui décrit ses symptômes. Sois cohérent avec le scénario.
        Réponse courte (1-2 phrases max).
        """
        
        return await callDeepSeekAPI(prompt: prompt) ?? generateLocalDiagnosisResponse(scenario: scenario, question: currentQuestion)
    }
    
    // MARK: - Circuit Analysis
    func analyzeCircuit(
        components: [String],
        connections: [(String, String)],
        problem: String
    ) async -> String {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            return generateLocalCircuitAnalysis(problem: problem)
        }
        
        let prompt = """
        Tu es un expert en circuits électriques automobiles.
        
        Composants: \(components.joined(separator: ", "))
        Connexions: \(connections.map { "\($0.0) -> \($0.1)" }.joined(separator: ", "))
        Problème: \(problem)
        
        Explique le problème et comment le corriger (2-3 phrases max).
        """
        
        return await callDeepSeekAPI(prompt: prompt) ?? generateLocalCircuitAnalysis(problem: problem)
    }
    
    // MARK: - Private: DeepSeek API Call
    private func callDeepSeekAPI(prompt: String) async -> String? {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else { return nil }
        
        guard let url = URL(string: "https://api.deepseek.com/v1/chat/completions") else { return nil }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 10.0
        
        let payload: [String: Any] = [
            "model": "deepseek-chat",
            "messages": [
                ["role": "system", "content": "Tu es un assistant mécanique expert, pédagogique et concis."],
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.7,
            "max_tokens": 200
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) {
                // Utiliser le même modèle DeepSeekChatResponse défini dans ChatbotView.swift
            struct DeepSeekResponse: Codable {
                let choices: [Choice]?
                struct Choice: Codable {
                    let message: Message?
                }
                struct Message: Codable {
                    let content: String?
                }
            }
            let decoded = try JSONDecoder().decode(DeepSeekResponse.self, from: data)
            if let choices = decoded.choices,
               let firstChoice = choices.first,
               let message = firstChoice.message,
               let content = message.content {
                return content.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            }
        } catch {
            print("Erreur API DeepSeek: \(error)")
        }
        
        return nil
    }
    
    // MARK: - Fallback Local Responses
    private func generateLocalHint(for part: EnginePart, placedParts: [String], error: String?) -> String {
        if let error = error {
            if error.contains("ordre") {
                return "Assure-toi de monter les pièces dans le bon ordre. \(part.frenchName) nécessite que certaines pièces soient déjà en place."
            }
        }
        
        if !part.connectedParts.isEmpty && !placedParts.contains(part.connectedParts.first!) {
            let missing = part.connectedParts.first!
            if missing == "block" {
                return "Commence par monter le bloc moteur, c'est la base de tout !"
            } else if missing == "crankshaft" {
                return "Le vilebrequin doit être monté avant les pistons."
            }
        }
        
        return "\(part.frenchName): \(part.function). Place-le au bon endroit dans le moteur."
    }
    
    private func generateLocalExplanation(question: String, userAnswer: String, correctAnswer: String, isCorrect: Bool) -> String {
        if isCorrect {
            return "Exactement ! \(correctAnswer) est la bonne réponse. Excellent travail !"
        } else {
            return "Ce n'est pas correct. La bonne réponse est \(correctAnswer). Prends le temps de réviser ce concept."
        }
    }
    
    private func generateLocalDiagnosisResponse(scenario: String, question: String) -> String {
        let lower = question.lowercased()
        if lower.contains("bruit") || lower.contains("son") {
            return "Oui, j'entends un bruit anormal. C'est assez bruyant."
        } else if lower.contains("voyant") || lower.contains("température") {
            return "Le voyant de température est allumé depuis ce matin."
        } else if lower.contains("démarrage") || lower.contains("démarre") {
            return "Non, le moteur ne démarre pas du tout. Rien ne se passe."
        }
        return "Je ne peux pas bien décrire ce symptôme. Peux-tu poser une question plus précise ?"
    }
    
    private func generateLocalCircuitAnalysis(problem: String) -> String {
        if problem.contains("courant") || problem.contains("passer") {
            return "Le courant ne passe pas. Vérifie les connexions et assure-toi que tous les composants sont correctement branchés."
        } else if problem.contains("court-circuit") {
            return "Il y a un court-circuit. Un fil touche probablement une masse ou un autre fil. Vérifie l'isolation."
        }
        return "Analyse le circuit étape par étape pour identifier le problème."
    }
}

// MARK: - Note: DeepSeekChatResponse est défini dans ChatbotView.swift
// Réutilisation du même modèle pour la cohérence

