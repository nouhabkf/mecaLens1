//
//  QuizService.swift
//  mecaLens1
//
//  Service professionnel de génération de quiz avec IA Gemini
//

import Foundation

@MainActor
class QuizService: ObservableObject {
    static let shared = QuizService()
    
    private init() {}
    
    // Cache pour éviter les répétitions
    private var generatedQuestionsCache: [String: Set<String>] = [:]
    private var quizHistory: [String: [QuizData]] = [:]
    
    private func getAPIKey() -> String? {
        Bundle.main.object(forInfoDictionaryKey: "GEMINI_API_KEY") as? String
    }
    
    private let model = "gemini-1.5-flash"
    private var apiURL: String {
        "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent"
    }
    
    // Génère un quiz professionnel avec questions non répétitives
    func generateQuiz(for topic: String, numberOfQuestions: Int = 15, difficulty: QuizDifficulty = .medium) async throws -> QuizData {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            // Fallback amélioré si pas de clé API
            return generateEnhancedFallbackQuiz(for: topic, numberOfQuestions: numberOfQuestions, difficulty: difficulty)
        }
        
        // Récupérer les questions déjà générées pour ce topic
        let previousQuestions = getPreviousQuestions(for: topic)
        
        guard let url = URL(string: apiURL) else {
            throw QuizError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30.0
        
        // Prompt système professionnel et détaillé
        let systemInstruction = """
        Tu es un expert en mécanique automobile avec plus de 20 ans d'expérience. Tu crées des quiz éducatifs professionnels pour des mécaniciens et passionnés d'automobile.
        
        RÈGLES STRICTES:
        1. Génère EXACTEMENT \(numberOfQuestions) questions UNIQUES et NON RÉPÉTITIVES sur le thème "\(topic)"
        2. Chaque question doit être différente et couvrir un aspect distinct du sujet
        3. Niveau de difficulté: \(difficulty.rawValue)
        4. Chaque question doit avoir 4 options de réponse (A, B, C, D) avec une seule bonne réponse
        5. Les mauvaises réponses doivent être plausibles mais clairement incorrectes
        6. Inclus des questions sur: théorie, pratique, diagnostic, entretien, réparation, spécifications techniques
        7. Varie les types de questions: définition, fonctionnement, diagnostic, calcul, comparaison
        8. Évite les questions trop simples ou évidentes
        9. Inclus une explication technique détaillée pour chaque question
        
        QUESTIONS DÉJÀ UTILISÉES (À ÉVITER):
        \(previousQuestions.isEmpty ? "Aucune" : previousQuestions.joined(separator: "\n- "))
        
        Format JSON strict:
        {
            "title": "Quiz professionnel: \(topic)",
            "questions": [
                {
                    "question": "Texte de la question unique et précise",
                    "options": ["Option A", "Option B", "Option C", "Option D"],
                    "correctAnswer": 0,
                    "explanation": "Explication technique détaillée de la bonne réponse"
                }
            ]
        }
        
        IMPORTANT: 
        - Génère EXACTEMENT \(numberOfQuestions) questions
        - Chaque question doit être UNIQUE et NON RÉPÉTITIVE
        - Les questions doivent être variées et couvrir différents aspects du sujet
        - Réponds UNIQUEMENT avec le JSON valide, sans texte supplémentaire
        """
        
        let payload: [String: Any] = [
            "contents": [
                [
                    "role": "user",
                    "parts": [
                        ["text": "Génère un quiz professionnel sur \(topic) avec \(numberOfQuestions) questions uniques de niveau \(difficulty.rawValue)."]
                    ]
                ]
            ],
            "systemInstruction": [
                "parts": [
                    ["text": systemInstruction]
                ]
            ],
            "generationConfig": [
                "temperature": 0.8, // Plus créatif pour éviter les répétitions
                "topK": 40,
                "topP": 0.95,
                "maxOutputTokens": 4000, // Plus de tokens pour plus de questions
                "candidateCount": 1
            ]
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: payload, options: [])
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let http = response as? HTTPURLResponse {
            guard (200...299).contains(http.statusCode) else {
                if let bodyString = String(data: data, encoding: .utf8) {
                    print("[Quiz Gemini] Erreur HTTP \(http.statusCode): \(bodyString)")
                }
                throw QuizError.apiError
            }
        }
        
        let decoder = JSONDecoder()
        let apiResponse = try decoder.decode(GeminiQuizResponse.self, from: data)
        
        guard let content = apiResponse.candidates.first?.content.parts.first?.text else {
            throw QuizError.invalidResponse
        }
        
        // Nettoyer le contenu (enlever markdown si présent)
        let cleanedContent = content
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Parser le JSON
        if let jsonData = cleanedContent.data(using: .utf8),
           var quizData = try? decoder.decode(QuizData.self, from: jsonData) {
            
            // S'assurer qu'on a le bon nombre de questions
            if quizData.questions.count < numberOfQuestions {
                // Compléter avec des questions fallback si nécessaire
                let fallback = generateEnhancedFallbackQuiz(for: topic, numberOfQuestions: numberOfQuestions - quizData.questions.count, difficulty: difficulty)
                quizData.questions.append(contentsOf: fallback.questions)
            }
            
            // Limiter au nombre exact demandé
            quizData.questions = Array(quizData.questions.prefix(numberOfQuestions))
            
            // Ajouter des explications si manquantes
            for i in 0..<quizData.questions.count {
                if quizData.questions[i].explanation == nil || quizData.questions[i].explanation!.isEmpty {
                    quizData.questions[i].explanation = generateExplanation(for: quizData.questions[i], topic: topic)
                }
            }
            
            // Mettre en cache les questions générées
            cacheQuestions(quizData.questions, for: topic)
            
            return quizData
        } else {
            // Si le parsing échoue, utiliser le fallback amélioré
            return generateEnhancedFallbackQuiz(for: topic, numberOfQuestions: numberOfQuestions, difficulty: difficulty)
        }
    }
    
    // Récupère les questions précédemment générées pour éviter les répétitions
    private func getPreviousQuestions(for topic: String) -> [String] {
        return Array(generatedQuestionsCache[topic.lowercased()] ?? [])
    }
    
    // Met en cache les questions générées
    private func cacheQuestions(_ questions: [QuizQuestion], for topic: String) {
        let topicKey = topic.lowercased()
        if generatedQuestionsCache[topicKey] == nil {
            generatedQuestionsCache[topicKey] = Set<String>()
        }
        for question in questions {
            generatedQuestionsCache[topicKey]?.insert(question.question.lowercased())
        }
    }
    
    // Génère une explication pour une question
    private func generateExplanation(for question: QuizQuestion, topic: String) -> String {
        let correctOption = question.options[question.correctAnswer]
        return "La bonne réponse est: \(correctOption). Cette réponse est correcte car elle correspond aux principes techniques et aux bonnes pratiques en mécanique automobile concernant \(topic)."
    }
    
    // Fallback amélioré avec plus de questions et explications
    private func generateEnhancedFallbackQuiz(for topic: String, numberOfQuestions: Int, difficulty: QuizDifficulty) -> QuizData {
        var allQuestions: [QuizQuestion] = []
        
        let baseQuestions = getBaseQuestions(for: topic)
        allQuestions.append(contentsOf: baseQuestions)
        
        // Générer des variantes pour éviter les répétitions exactes
        while allQuestions.count < numberOfQuestions {
            let baseQuestion = baseQuestions.randomElement()!
            let variant = createQuestionVariant(from: baseQuestion, topic: topic)
            allQuestions.append(variant)
        }
        
        // Mélanger et limiter
        allQuestions.shuffle()
        allQuestions = Array(allQuestions.prefix(numberOfQuestions))
        
        return QuizData(
            title: "Quiz professionnel: \(topic)",
            questions: allQuestions
        )
    }
    
    // Crée une variante d'une question pour éviter les répétitions exactes
    private func createQuestionVariant(from question: QuizQuestion, topic: String) -> QuizQuestion {
        // Créer une variante en modifiant légèrement la formulation
        let variantQuestion = question.question.replacingOccurrences(of: "Quelle est", with: "Quel est")
            .replacingOccurrences(of: "Qu'est-ce que", with: "Que représente")
        
        return QuizQuestion(
            question: variantQuestion,
            options: question.options,
            correctAnswer: question.correctAnswer,
            explanation: question.explanation ?? generateExplanation(for: question, topic: topic)
        )
    }
    
    // Questions de base par thème (beaucoup plus nombreuses)
    private func getBaseQuestions(for topic: String) -> [QuizQuestion] {
        let lowerTopic = topic.lowercased()
        
        if lowerTopic.contains("moteur") || lowerTopic.contains("engine") {
            return getEngineQuestions()
        } else if lowerTopic.contains("frein") || lowerTopic.contains("brake") {
            return getBrakeQuestions()
        } else if lowerTopic.contains("électr") || lowerTopic.contains("electr") {
            return getElectricalQuestions()
        } else if lowerTopic.contains("refroidissement") || lowerTopic.contains("cooling") {
            return getCoolingQuestions()
        } else if lowerTopic.contains("transmission") {
            return getTransmissionQuestions()
        } else if lowerTopic.contains("suspension") {
            return getSuspensionQuestions()
        } else {
            return getGeneralQuestions()
        }
    }
    
    private func getEngineQuestions() -> [QuizQuestion] {
        return [
            QuizQuestion(
                question: "Quelle est la fonction principale du vilebrequin dans un moteur?",
                options: [
                    "Transformer le mouvement linéaire des pistons en mouvement rotatif",
                    "Refroidir le moteur",
                    "Filtrer l'huile",
                    "Générer de l'électricité"
                ],
                correctAnswer: 0,
                explanation: "Le vilebrequin transforme le mouvement linéaire alternatif des pistons en mouvement rotatif continu, permettant ainsi de transmettre la puissance aux roues."
            ),
            QuizQuestion(
                question: "Qu'est-ce que le taux de compression d'un moteur?",
                options: [
                    "Le rapport entre le volume du cylindre à l'admission et à la compression",
                    "La pression de l'huile",
                    "La température du moteur",
                    "Le nombre de tours par minute"
                ],
                correctAnswer: 0,
                explanation: "Le taux de compression est le rapport entre le volume du cylindre quand le piston est au point mort bas (admission) et quand il est au point mort haut (compression)."
            ),
            QuizQuestion(
                question: "Quelle est la différence entre un moteur à essence et un moteur diesel?",
                options: [
                    "Le diesel utilise l'auto-inflammation, l'essence utilise des bougies",
                    "Le diesel est plus léger",
                    "L'essence est plus puissante",
                    "Aucune différence"
                ],
                correctAnswer: 0,
                explanation: "Le moteur diesel utilise l'auto-inflammation du carburant par compression, tandis que le moteur à essence nécessite des bougies d'allumage pour enflammer le mélange air-carburant."
            ),
            QuizQuestion(
                question: "Qu'est-ce que la culasse dans un moteur?",
                options: [
                    "La partie supérieure qui ferme les cylindres et contient les soupapes",
                    "Un filtre à carburant",
                    "Un système de refroidissement",
                    "Une pompe à huile"
                ],
                correctAnswer: 0,
                explanation: "La culasse est la pièce qui ferme le haut des cylindres et contient les soupapes d'admission et d'échappement, ainsi que les chambres de combustion."
            ),
            QuizQuestion(
                question: "Quelle est la fonction de la courroie de distribution?",
                options: [
                    "Synchroniser la rotation du vilebrequin et de l'arbre à cames",
                    "Transmettre la puissance aux roues",
                    "Refroidir le moteur",
                    "Filtrer l'air"
                ],
                correctAnswer: 0,
                explanation: "La courroie de distribution synchronise la rotation du vilebrequin et de l'arbre à cames pour que les soupapes s'ouvrent et se ferment au bon moment par rapport aux pistons."
            ),
            QuizQuestion(
                question: "Qu'est-ce qu'un turbo-compresseur?",
                options: [
                    "Un système qui utilise les gaz d'échappement pour comprimer l'air d'admission",
                    "Un filtre à air",
                    "Un système de freinage",
                    "Une batterie"
                ],
                correctAnswer: 0,
                explanation: "Le turbo-compresseur utilise l'énergie des gaz d'échappement pour faire tourner une turbine qui comprime l'air d'admission, augmentant ainsi la puissance du moteur."
            ),
            QuizQuestion(
                question: "Quelle est la fonction des segments de piston?",
                options: [
                    "Étanchéifier la chambre de combustion et racler l'huile",
                    "Refroidir le piston",
                    "Transmettre la puissance",
                    "Filtrer l'air"
                ],
                correctAnswer: 0,
                explanation: "Les segments assurent l'étanchéité entre le piston et le cylindre, empêchant les gaz de combustion de s'échapper et l'huile de monter dans la chambre de combustion."
            ),
            QuizQuestion(
                question: "Qu'est-ce que le point mort haut (PMH)?",
                options: [
                    "La position la plus haute du piston dans le cylindre",
                    "La position la plus basse du piston",
                    "La température maximale du moteur",
                    "La pression maximale"
                ],
                correctAnswer: 0,
                explanation: "Le point mort haut (PMH) est la position où le piston atteint son point le plus haut dans le cylindre, marquant la fin de la compression et le début de la détente."
            ),
            QuizQuestion(
                question: "Quelle est la différence entre un moteur 4 temps et un moteur 2 temps?",
                options: [
                    "Le 4 temps a 4 phases (admission, compression, détente, échappement), le 2 temps en a 2",
                    "Le 2 temps est plus puissant",
                    "Le 4 temps consomme plus",
                    "Aucune différence"
                ],
                correctAnswer: 0,
                explanation: "Un moteur 4 temps effectue un cycle complet en 4 mouvements du piston (2 tours de vilebrequin), tandis qu'un moteur 2 temps le fait en 2 mouvements (1 tour de vilebrequin)."
            ),
            QuizQuestion(
                question: "Qu'est-ce que l'avance à l'allumage?",
                options: [
                    "Le moment où la bougie enflamme le mélange avant le PMH",
                    "La température du moteur",
                    "La pression de l'huile",
                    "Le régime moteur"
                ],
                correctAnswer: 0,
                explanation: "L'avance à l'allumage est le moment où la bougie d'allumage enflamme le mélange air-carburant avant que le piston n'atteigne le point mort haut, pour optimiser la combustion."
            )
        ]
    }
    
    private func getBrakeQuestions() -> [QuizQuestion] {
        return [
            QuizQuestion(
                question: "Quelle est la fonction principale du système de freinage?",
                options: [
                    "Ralentir ou arrêter le véhicule en toute sécurité",
                    "Accélérer le véhicule",
                    "Refroidir le moteur",
                    "Générer de l'électricité"
                ],
                correctAnswer: 0,
                explanation: "Le système de freinage convertit l'énergie cinétique du véhicule en chaleur par friction, permettant de ralentir ou d'arrêter le véhicule de manière contrôlée."
            ),
            QuizQuestion(
                question: "Qu'est-ce qu'une plaquette de frein?",
                options: [
                    "Un composant qui frotte contre le disque pour créer la friction",
                    "Un disque métallique",
                    "Un système hydraulique",
                    "Un capteur de vitesse"
                ],
                correctAnswer: 0,
                explanation: "Les plaquettes de frein sont des composants en matériau de friction qui sont pressés contre les disques de frein pour créer la friction nécessaire au freinage."
            ),
            QuizQuestion(
                question: "Quelle est la fonction du liquide de frein?",
                options: [
                    "Transmettre la pression du maître-cylindre aux étriers",
                    "Refroidir les freins",
                    "Lubrifier les plaquettes",
                    "Nettoyer les disques"
                ],
                correctAnswer: 0,
                explanation: "Le liquide de frein transmet la pression exercée sur la pédale de frein depuis le maître-cylindre jusqu'aux étriers, actionnant ainsi les plaquettes."
            ),
            QuizQuestion(
                question: "Qu'est-ce que l'ABS (Anti-lock Braking System)?",
                options: [
                    "Un système qui empêche le blocage des roues lors du freinage",
                    "Un type de plaquette",
                    "Un liquide de frein spécial",
                    "Un système de frein à main"
                ],
                correctAnswer: 0,
                explanation: "L'ABS empêche le blocage des roues en modulant la pression de freinage, permettant au conducteur de garder le contrôle directionnel pendant un freinage d'urgence."
            ),
            QuizQuestion(
                question: "Quand faut-il remplacer les plaquettes de frein?",
                options: [
                    "Quand l'épaisseur est inférieure à 3-4 mm",
                    "Tous les 10 000 km",
                    "Tous les ans",
                    "Jamais"
                ],
                correctAnswer: 0,
                explanation: "Les plaquettes doivent être remplacées lorsque leur épaisseur atteint 3-4 mm pour maintenir l'efficacité du freinage et éviter d'endommager les disques."
            )
        ]
    }
    
    private func getElectricalQuestions() -> [QuizQuestion] {
        return [
            QuizQuestion(
                question: "Quelle est la fonction de la batterie dans un véhicule?",
                options: [
                    "Fournir l'énergie électrique pour démarrer et alimenter les systèmes",
                    "Refroidir le moteur",
                    "Transmettre la puissance",
                    "Filtrer l'air"
                ],
                correctAnswer: 0,
                explanation: "La batterie fournit l'énergie électrique nécessaire au démarreur pour lancer le moteur et alimente les systèmes électriques lorsque le moteur est arrêté."
            ),
            QuizQuestion(
                question: "Qu'est-ce qu'un alternateur?",
                options: [
                    "Un générateur qui recharge la batterie et alimente les systèmes électriques",
                    "Un moteur électrique",
                    "Un filtre à air",
                    "Un système de freinage"
                ],
                correctAnswer: 0,
                explanation: "L'alternateur convertit l'énergie mécanique du moteur en énergie électrique pour recharger la batterie et alimenter tous les systèmes électriques du véhicule."
            ),
            QuizQuestion(
                question: "Quelle est la tension standard d'une batterie de voiture?",
                options: [
                    "12 volts",
                    "6 volts",
                    "24 volts",
                    "48 volts"
                ],
                correctAnswer: 0,
                explanation: "La plupart des véhicules modernes utilisent une batterie de 12 volts, bien que certains véhicules lourds utilisent 24 volts."
            ),
            QuizQuestion(
                question: "Qu'est-ce qu'un fusible?",
                options: [
                    "Un composant qui protège les circuits en cas de surcharge",
                    "Un fil électrique",
                    "Un interrupteur",
                    "Une batterie"
                ],
                correctAnswer: 0,
                explanation: "Un fusible est un dispositif de protection qui coupe le circuit électrique en cas de surintensité, protégeant ainsi les composants électriques contre les dommages."
            )
        ]
    }
    
    private func getCoolingQuestions() -> [QuizQuestion] {
        return [
            QuizQuestion(
                question: "Quelle est la fonction principale d'un radiateur?",
                options: [
                    "Refroidir le liquide de refroidissement du moteur",
                    "Chauffer l'habitacle",
                    "Filtrer l'air",
                    "Générer de l'électricité"
                ],
                correctAnswer: 0,
                explanation: "Le radiateur dissipe la chaleur du liquide de refroidissement en le refroidissant avant qu'il ne retourne dans le moteur pour maintenir une température optimale."
            ),
            QuizQuestion(
                question: "Qu'est-ce que le thermostat?",
                options: [
                    "Une vanne qui régule la circulation du liquide de refroidissement",
                    "Un capteur de température",
                    "Une pompe à eau",
                    "Un filtre"
                ],
                correctAnswer: 0,
                explanation: "Le thermostat est une vanne thermique qui s'ouvre et se ferme pour réguler la circulation du liquide de refroidissement, maintenant le moteur à sa température optimale."
            )
        ]
    }
    
    private func getTransmissionQuestions() -> [QuizQuestion] {
        return [
            QuizQuestion(
                question: "Quelle est la fonction de la transmission?",
                options: [
                    "Transmettre la puissance du moteur aux roues avec différents rapports",
                    "Refroidir le moteur",
                    "Filtrer l'huile",
                    "Générer de l'électricité"
                ],
                correctAnswer: 0,
                explanation: "La transmission adapte le couple et la vitesse de rotation du moteur aux besoins du véhicule en utilisant différents rapports de démultiplication."
            )
        ]
    }
    
    private func getSuspensionQuestions() -> [QuizQuestion] {
        return [
            QuizQuestion(
                question: "Qu'est-ce qu'un amortisseur?",
                options: [
                    "Un composant qui absorbe les chocs et vibrations",
                    "Un système de freinage",
                    "Un filtre à air",
                    "Une batterie"
                ],
                correctAnswer: 0,
                explanation: "Les amortisseurs contrôlent les oscillations des ressorts, absorbant les chocs et vibrations pour assurer le confort et la stabilité du véhicule."
            )
        ]
    }
    
    private func getGeneralQuestions() -> [QuizQuestion] {
        return [
            QuizQuestion(
                question: "Qu'est-ce qu'un filtre à air?",
                options: [
                    "Un composant qui nettoie l'air avant qu'il n'entre dans le moteur",
                    "Un système de freinage",
                    "Une batterie",
                    "Un alternateur"
                ],
                correctAnswer: 0,
                explanation: "Le filtre à air nettoie l'air d'admission en retenant les particules et impuretés, protégeant ainsi le moteur contre l'usure prématurée."
            ),
            QuizQuestion(
                question: "Quelle est la fonction de l'huile moteur?",
                options: [
                    "Lubrifier, nettoyer et protéger les pièces du moteur",
                    "Refroidir le moteur",
                    "Alimenter le système électrique",
                    "Filtrer l'air"
                ],
                correctAnswer: 0,
                explanation: "L'huile moteur réduit la friction entre les pièces mobiles, nettoie les dépôts, refroidit les composants et protège contre la corrosion."
            )
        ]
    }
}

// MARK: - Models
enum QuizDifficulty: String, Codable {
    case easy = "Facile"
    case medium = "Moyen"
    case hard = "Difficile"
    case expert = "Expert"
}

struct QuizData: Codable {
    let title: String
    var questions: [QuizQuestion]
}

struct QuizQuestion: Codable, Identifiable {
    let id = UUID()
    let question: String
    let options: [String]
    let correctAnswer: Int
    var explanation: String?
    
    enum CodingKeys: String, CodingKey {
        case question, options, correctAnswer, explanation
    }
}

enum QuizError: Error {
    case invalidURL
    case apiError
    case invalidResponse
}

// MARK: - Gemini Response Models
struct GeminiQuizResponse: Codable {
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
