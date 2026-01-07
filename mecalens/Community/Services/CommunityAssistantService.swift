//
//  CommunityAssistantService.swift
//  mecaLens1
//
//  Service IA pour modération et assistance communautaire
//  ⚠️ L'IA ne publie JAMAIS sans validation utilisateur
//

import Foundation

@MainActor
class CommunityAssistantService: ObservableObject {
    static let shared = CommunityAssistantService()
    
    private init() {}
    
    private func getAPIKey() -> String? {
        Bundle.main.object(forInfoDictionaryKey: "GEMINI_API_KEY") as? String
    }
    
    private let model = "gemini-1.5-flash"
    private var apiURL: String {
        "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent"
    }
    
    // MARK: - Reformuler une question floue
    func reformulateQuestion(_ question: String, partName: String? = nil) async -> String? {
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
        Tu es un assistant pour une communauté automobile technique.
        
        RÔLE:
        - Reformuler les questions floues ou vagues pour les rendre claires et précises
        - Garder le sens exact de ce que l'utilisateur demande
        - Utiliser un vocabulaire technique approprié mais accessible
        - Limiter à 2 lignes maximum
        
        RÈGLES:
        - Ne jamais ajouter d'informations que l'utilisateur n'a pas mentionnées
        - Ne jamais faire de diagnostic ou de conclusion
        - Juste reformuler pour plus de clarté et de précision
        - Réponds UNIQUEMENT avec la question reformulée, sans explication
        """
        
        let context = partName != nil ? "Pièce concernée: \(partName!)\n\n" : ""
        
        let payload: [String: Any] = [
            "contents": [
                [
                    "role": "user",
                    "parts": [
                        ["text": "\(context)Reformule cette question de manière claire et précise (max 2 lignes) :\n\n\(question)"]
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
                "maxOutputTokens": 200
            ]
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, _) = try await URLSession.shared.data(for: request)
            
            let decoder = JSONDecoder()
            let response = try decoder.decode(GeminiResponse.self, from: data)
            
            return response.candidates.first?.content.parts.first?.text.trimmingCharacters(in: .whitespacesAndNewlines)
        } catch {
            print("[CommunityAssistant] Erreur reformulation: \(error)")
            return nil
        }
    }
    
    // MARK: - Suggérer des discussions existantes similaires
    func suggestSimilarDiscussions(_ question: String, existingDiscussions: [Discussion]) async -> [UUID] {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty, !existingDiscussions.isEmpty else {
            return []
        }
        
        guard let url = URL(string: apiURL) else { return [] }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15.0
        
        let systemInstruction = """
        Tu es un assistant pour détecter les discussions similaires.
        
        RÔLE:
        - Identifier les discussions existantes qui sont similaires à la nouvelle question
        - Retourner uniquement les IDs des discussions vraiment similaires (pas juste le même thème général)
        
        RÈGLES:
        - Sois strict : ne suggère que les discussions qui traitent vraiment du même problème
        - Retourne UNIQUEMENT une liste d'IDs séparés par des virgules, rien d'autre
        - Format: "id1,id2,id3" ou "aucun" si rien de similaire
        """
        
        let discussionsList = existingDiscussions.prefix(20).map { d in
            "ID: \(d.id.uuidString) - \(d.title)"
        }.joined(separator: "\n")
        
        let payload: [String: Any] = [
            "contents": [
                [
                    "role": "user",
                    "parts": [
                        ["text": "Question: \(question)\n\nDiscussions existantes:\n\(discussionsList)\n\nIdentifie les discussions similaires (IDs uniquement, séparés par virgules):"]
                    ]
                ]
            ],
            "systemInstruction": [
                "parts": [
                    ["text": systemInstruction]
                ]
            ],
            "generationConfig": [
                "temperature": 0.2,
                "maxOutputTokens": 100
            ]
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, _) = try await URLSession.shared.data(for: request)
            
            let decoder = JSONDecoder()
            let response = try decoder.decode(GeminiResponse.self, from: data)
            
            guard let text = response.candidates.first?.content.parts.first?.text else {
                return []
            }
            
            let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if cleaned == "aucun" || cleaned.isEmpty {
                return []
            }
            
            // Parser les IDs
            let ids = cleaned.split(separator: ",").compactMap { uuidString in
                UUID(uuidString: String(uuidString).trimmingCharacters(in: .whitespaces))
            }
            
            return ids
        } catch {
            print("[CommunityAssistant] Erreur suggestions: \(error)")
            return []
        }
    }
    
    // MARK: - Résumer un fil de discussion long
    func summarizeDiscussion(_ discussion: Discussion, answers: [Answer]) async -> String? {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            return nil
        }
        
        guard let url = URL(string: apiURL) else { return nil }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 20.0
        
        let systemInstruction = """
        Tu es un assistant pour résumer les discussions techniques automobiles.
        
        RÔLE:
        - Créer un résumé concis et structuré d'une discussion
        - Mettre en avant les points clés et solutions proposées
        - Utiliser un format clair et professionnel
        
        RÈGLES:
        - Résumé en 3-5 points maximum
        - Mettre en avant les réponses confirmées
        - Format: Liste à puces simple
        """
        
        let answersText = answers.prefix(10).map { a in
            "[\(a.answerType.rawValue)] \(a.content)"
        }.joined(separator: "\n\n")
        
        let payload: [String: Any] = [
            "contents": [
                [
                    "role": "user",
                    "parts": [
                        ["text": "Question: \(discussion.title)\n\n\(discussion.content)\n\nRéponses:\n\(answersText)\n\nRésume cette discussion:"]
                    ]
                ]
            ],
            "systemInstruction": [
                "parts": [
                    ["text": systemInstruction]
                ]
            ],
            "generationConfig": [
                "temperature": 0.4,
                "maxOutputTokens": 300
            ]
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, _) = try await URLSession.shared.data(for: request)
            
            let decoder = JSONDecoder()
            let response = try decoder.decode(GeminiResponse.self, from: data)
            
            return response.candidates.first?.content.parts.first?.text.trimmingCharacters(in: .whitespacesAndNewlines)
        } catch {
            print("[CommunityAssistant] Erreur résumé: \(error)")
            return nil
        }
    }
    
    // MARK: - Proposer des réponses pertinentes existantes
    func suggestRelevantAnswers(_ question: String, existingAnswers: [Answer]) async -> [UUID] {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty, !existingAnswers.isEmpty else {
            return []
        }
        
        guard let url = URL(string: apiURL) else { return [] }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15.0
        
        let systemInstruction = """
        Tu es un assistant pour identifier les réponses pertinentes.
        
        RÔLE:
        - Identifier les réponses existantes qui pourraient répondre à la question
        - Prioriser les réponses confirmées et avec photos
        
        RÈGLES:
        - Retourne UNIQUEMENT les IDs des réponses pertinentes, séparés par des virgules
        - Format: "id1,id2" ou "aucun"
        """
        
        let answersList = existingAnswers.prefix(15).map { a in
            "ID: \(a.id.uuidString) [\(a.answerType.rawValue)] \(a.content.prefix(100))"
        }.joined(separator: "\n")
        
        let payload: [String: Any] = [
            "contents": [
                [
                    "role": "user",
                    "parts": [
                        ["text": "Question: \(question)\n\nRéponses existantes:\n\(answersList)\n\nIdentifie les réponses pertinentes (IDs uniquement):"]
                    ]
                ]
            ],
            "systemInstruction": [
                "parts": [
                    ["text": systemInstruction]
                ]
            ],
            "generationConfig": [
                "temperature": 0.2,
                "maxOutputTokens": 100
            ]
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, _) = try await URLSession.shared.data(for: request)
            
            let decoder = JSONDecoder()
            let response = try decoder.decode(GeminiResponse.self, from: data)
            
            guard let text = response.candidates.first?.content.parts.first?.text else {
                return []
            }
            
            let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if cleaned == "aucun" || cleaned.isEmpty {
                return []
            }
            
            let ids = cleaned.split(separator: ",").compactMap { uuidString in
                UUID(uuidString: String(uuidString).trimmingCharacters(in: .whitespaces))
            }
            
            return ids
        } catch {
            print("[CommunityAssistant] Erreur suggestions réponses: \(error)")
            return []
        }
    }
}

// MARK: - Gemini Response Model
private struct CommunityGeminiResponse: Codable {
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

