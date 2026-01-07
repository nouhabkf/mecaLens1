//
//  QuizQuestion.swift
//  mecaLens1
//
//  Modèle pour les questions de quiz mécanique (jeu)
//

import Foundation

struct MechanicalQuizQuestion: Identifiable, Codable {
    let id: String
    let question: String
    let answers: [String]
    let correctAnswerIndex: Int
    let explanation: String
    let category: QuizCategory
    let difficulty: DifficultyLevel
    let imageName: String? // Optionnel pour questions avec images
    
    enum QuizCategory: String, Codable, CaseIterable {
        case engine = "Moteur"
        case transmission = "Transmission"
        case braking = "Freinage"
        case electrical = "Électricité"
        case cooling = "Refroidissement"
        case suspension = "Suspension"
    }
    
    enum DifficultyLevel: String, Codable {
        case beginner = "Débutant"
        case intermediate = "Intermédiaire"
        case advanced = "Avancé"
        
        var points: Int {
            switch self {
            case .beginner: return 10
            case .intermediate: return 20
            case .advanced: return 30
            }
        }
    }
}

// MARK: - Quiz Data
struct MechanicalQuizData {
    static let questions: [MechanicalQuizQuestion] = [
        // Moteur - Débutant
        MechanicalQuizQuestion(
            id: "engine_1",
            question: "Quel est le rôle principal du vilebrequin ?",
            answers: [
                "Transformer le mouvement linéaire des pistons en rotation",
                "Refroidir le moteur",
                "Alimenter en carburant",
                "Créer l'étincelle d'allumage"
            ],
            correctAnswerIndex: 0,
            explanation: "Le vilebrequin transforme le mouvement de va-et-vient des pistons en mouvement rotatif qui entraîne les roues.",
            category: .engine,
            difficulty: .beginner,
            imageName: nil
        ),
        MechanicalQuizQuestion(
            id: "engine_2",
            question: "Combien de temps dure généralement une bougie d'allumage ?",
            answers: [
                "30 000 km",
                "60 000 km",
                "100 000 km",
                "Toute la vie du véhicule"
            ],
            correctAnswerIndex: 1,
            explanation: "Les bougies d'allumage se changent généralement tous les 30 000 à 60 000 km selon le type de moteur.",
            category: .engine,
            difficulty: .beginner,
            imageName: nil
        ),
        // Transmission
        MechanicalQuizQuestion(
            id: "trans_1",
            question: "À quelle fréquence faut-il changer l'huile de boîte manuelle ?",
            answers: [
                "Jamais",
                "Tous les 20 000 km",
                "Tous les 60 000 km",
                "Uniquement en cas de fuite"
            ],
            correctAnswerIndex: 2,
            explanation: "L'huile de boîte manuelle doit être changée environ tous les 60 000 km pour maintenir une bonne lubrification.",
            category: .transmission,
            difficulty: .intermediate,
            imageName: nil
        ),
        // Freinage
        MechanicalQuizQuestion(
            id: "brake_1",
            question: "Quand faut-il remplacer les plaquettes de frein ?",
            answers: [
                "Quand elles font moins de 3mm d'épaisseur",
                "Tous les 10 000 km",
                "Uniquement si elles grincent",
                "Jamais, elles sont éternelles"
            ],
            correctAnswerIndex: 0,
            explanation: "Les plaquettes doivent être remplacées dès qu'elles atteignent 3mm d'épaisseur pour garantir la sécurité.",
            category: .braking,
            difficulty: .beginner,
            imageName: nil
        ),
        // Électricité
        MechanicalQuizQuestion(
            id: "electrical_1",
            question: "Quelle est la tension normale d'une batterie de voiture chargée ?",
            answers: [
                "6V",
                "12,6V",
                "24V",
                "220V"
            ],
            correctAnswerIndex: 1,
            explanation: "Une batterie 12V doit afficher environ 12,6V lorsqu'elle est chargée. En dessous de 12V, elle est déchargée.",
            category: .electrical,
            difficulty: .beginner,
            imageName: nil
        ),
        MechanicalQuizQuestion(
            id: "electrical_2",
            question: "Que fait l'alternateur ?",
            answers: [
                "Démarre le moteur",
                "Recharge la batterie et alimente l'électronique",
                "Règle la température",
                "Contrôle les freins"
            ],
            correctAnswerIndex: 1,
            explanation: "L'alternateur génère de l'électricité pour recharger la batterie et alimenter tous les systèmes électriques du véhicule.",
            category: .electrical,
            difficulty: .beginner,
            imageName: nil
        ),
        // Refroidissement
        MechanicalQuizQuestion(
            id: "cooling_1",
            question: "À quelle température normale fonctionne un moteur ?",
            answers: [
                "50-60°C",
                "80-90°C",
                "100-110°C",
                "120-130°C"
            ],
            correctAnswerIndex: 1,
            explanation: "Un moteur fonctionne normalement entre 80°C et 90°C. En dessous, il est en sous-chauffe, au-dessus, il surchauffe.",
            category: .cooling,
            difficulty: .beginner,
            imageName: nil
        ),
        // Moteur - Avancé
        MechanicalQuizQuestion(
            id: "engine_3",
            question: "Qu'est-ce que le taux de compression d'un moteur ?",
            answers: [
                "La pression dans les pneus",
                "Le rapport entre le volume max et min du cylindre",
                "La force de freinage",
                "La vitesse du moteur"
            ],
            correctAnswerIndex: 1,
            explanation: "Le taux de compression est le rapport entre le volume total du cylindre et le volume de la chambre de combustion. Plus il est élevé, plus le moteur est efficace.",
            category: .engine,
            difficulty: .advanced,
            imageName: nil
        )
    ]
}

