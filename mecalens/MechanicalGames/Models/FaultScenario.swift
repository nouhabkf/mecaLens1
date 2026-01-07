//
//  FaultScenario.swift
//  mecaLens1
//
//  Modèles pour les scénarios de pannes
//

import Foundation

struct FaultScenario: Identifiable {
    let id: String
    let title: String
    let description: String
    let symptoms: [String]
    let correctFault: String
    let explanation: String
    let difficulty: DifficultyLevel
    
    enum DifficultyLevel {
        case easy, medium, hard
        
        var points: Int {
            switch self {
            case .easy: return 50
            case .medium: return 100
            case .hard: return 150
            }
        }
    }
}

// MARK: - Fault Scenarios Data
struct FaultScenariosData {
    static let scenarios: [FaultScenario] = [
        FaultScenario(
            id: "no_start_1",
            title: "Moteur ne démarre pas",
            description: "Le véhicule ne démarre plus depuis ce matin. Aucun bruit au démarrage.",
            symptoms: [
                "Aucun bruit au démarrage",
                "Les phares s'allument mais faiblement",
                "Le tableau de bord s'éclaire normalement"
            ],
            correctFault: "Batterie déchargée",
            explanation: "L'absence de bruit et les phares faibles indiquent une batterie déchargée. Vérifiez la tension de la batterie (doit être > 12,6V).",
            difficulty: .easy
        ),
        FaultScenario(
            id: "overheat_1",
            title: "Surchauffe moteur",
            description: "Le voyant de température s'allume après 10 minutes de conduite.",
            symptoms: [
                "Voyant température allumé",
                "Fumée blanche sous le capot",
                "Température montée à 110°C"
            ],
            correctFault: "Niveau liquide de refroidissement insuffisant",
            explanation: "La surchauffe avec fumée blanche indique un problème de refroidissement. Vérifiez le niveau du liquide de refroidissement et l'état du radiateur.",
            difficulty: .easy
        ),
        FaultScenario(
            id: "brake_noise_1",
            title: "Bruit de freinage",
            description: "Grincement métallique lors du freinage, surtout au ralenti.",
            symptoms: [
                "Grincement métallique",
                "Bruit plus fort à basse vitesse",
                "Vibrations dans la pédale"
            ],
            correctFault: "Plaquettes de frein usées",
            explanation: "Le grincement métallique indique que les plaquettes sont usées et que les supports métalliques frottent sur les disques. Remplacement urgent nécessaire.",
            difficulty: .easy
        ),
        FaultScenario(
            id: "engine_misfire_1",
            title: "Ratés moteur",
            description: "Le moteur broute à l'accélération, perte de puissance.",
            symptoms: [
                "Ratés à l'accélération",
                "Voyant moteur clignotant",
                "Perte de puissance",
                "Consommation augmentée"
            ],
            correctFault: "Bougie d'allumage défectueuse",
            explanation: "Les ratés et le voyant moteur indiquent un problème d'allumage. Vérifiez les bougies et les bobines d'allumage.",
            difficulty: .medium
        ),
        FaultScenario(
            id: "transmission_1",
            title: "Problème de transmission",
            description: "À-coups lors des changements de vitesse, transmission automatique.",
            symptoms: [
                "À-coups lors des changements",
                "Changements difficiles",
                "Voyant transmission allumé"
            ],
            correctFault: "Huile de transmission usée",
            explanation: "Les à-coups et changements difficiles indiquent que l'huile de transmission est usée ou en quantité insuffisante. Vidange et remplacement nécessaires.",
            difficulty: .medium
        ),
        FaultScenario(
            id: "alternator_1",
            title: "Problème électrique",
            description: "Le voyant batterie s'allume, les phares faiblissent au ralenti.",
            symptoms: [
                "Voyant batterie allumé",
                "Phares qui faiblissent au ralenti",
                "Batterie qui se décharge fréquemment"
            ],
            correctFault: "Alternateur défectueux",
            explanation: "Le voyant batterie et les phares qui faiblissent indiquent que l'alternateur ne recharge plus correctement la batterie. Testez la tension de charge (doit être 13,5-14,5V moteur allumé).",
            difficulty: .medium
        )
    ]
}

