// File: FaultEngine.swift
//
//  FaultEngine.swift
//  mecaLens1
//
//  Moteur d'analyse des pannes

import Foundation

@MainActor
class FaultEngine: ObservableObject {
    
    // MARK: - Analyze Fault
    func analyzeFault(context: FaultContext) async -> [PossibleCause] {
        // Simuler un délai d'analyse
        try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 seconde
        
        // Générer les causes probables selon le symptôme
        return generateCauses(for: context)
    }
    
    // MARK: - Generate Causes
    private func generateCauses(for context: FaultContext) -> [PossibleCause] {
        var causes: [PossibleCause] = []
        
        switch context.symptom {
        case .noise:
            causes = generateNoiseCauses(context: context)
        case .vibration:
            causes = generateVibrationCauses(context: context)
        case .smoke:
            causes = generateSmokeCauses(context: context)
        case .smell:
            causes = generateSmellCauses(context: context)
        case .overheating:
            causes = generateOverheatingCauses(context: context)
        case .powerLoss:
            causes = generatePowerLossCauses(context: context)
        case .hardStart:
            causes = generateHardStartCauses(context: context)
        case .other:
            causes = generateGenericCauses(context: context)
        }
        
        // Trier par probabilité décroissante
        return causes.sorted { $0.probability > $1.probability }
    }
    
    // MARK: - Noise Causes
    private func generateNoiseCauses(context: FaultContext) -> [PossibleCause] {
        [
            PossibleCause(
                title: "Sifflement du turbo",
                description: "Un sifflement aigu peut indiquer une fuite dans le système de suralimentation ou une usure du turbo.",
                probability: 0.35,
                partIds: ["turbo", "tuyau-suralimentation"],
                animationType: .rotation,
                diagnosticSteps: [
                    DiagnosticStep(title: "Vérifier la pression du turbo", description: "Contrôler la pression de suralimentation"),
                    DiagnosticStep(title: "Inspecter les tuyaux", description: "Rechercher des fissures ou déconnexions"),
                    DiagnosticStep(title: "Tester le turbo", description: "Vérifier le jeu axial et radial")
                ],
                shortTermActions: ["Réduire la charge moteur", "Vérifier le niveau d'huile"],
                longTermActions: ["Remplacer le turbo si nécessaire", "Nettoyer le système de suralimentation"],
                urgency: .high
            ),
            PossibleCause(
                title: "Cliquetis des soupapes",
                description: "Un cliquetis métallique peut indiquer un problème de jeu des soupapes ou d'usure des culbuteurs.",
                probability: 0.30,
                partIds: ["soupapes", "culbuteurs"],
                animationType: .vibration,
                diagnosticSteps: [
                    DiagnosticStep(title: "Vérifier le jeu des soupapes", description: "Mesurer le jeu à froid"),
                    DiagnosticStep(title: "Inspecter les culbuteurs", description: "Vérifier l'usure"),
                    DiagnosticStep(title: "Contrôler l'huile", description: "Vérifier la qualité et le niveau")
                ],
                shortTermActions: ["Vérifier le niveau d'huile", "Éviter les hauts régimes"],
                longTermActions: ["Ajuster le jeu des soupapes", "Remplacer les pièces usées"],
                urgency: .medium
            ),
            PossibleCause(
                title: "Grincement des freins",
                description: "Un grincement peut indiquer des plaquettes usées ou des disques rayés.",
                probability: 0.25,
                partIds: ["plaquettes-freins", "disques-freins"],
                animationType: .vibration,
                diagnosticSteps: [
                    DiagnosticStep(title: "Inspecter les plaquettes", description: "Vérifier l'épaisseur"),
                    DiagnosticStep(title: "Contrôler les disques", description: "Rechercher des rayures"),
                    DiagnosticStep(title: "Tester les freins", description: "Vérifier l'efficacité")
                ],
                shortTermActions: ["Réduire la vitesse", "Éviter les freinages brusques"],
                longTermActions: ["Remplacer les plaquettes", "Rectifier ou remplacer les disques"],
                urgency: .critical
            )
        ]
    }
    
    // MARK: - Vibration Causes
    private func generateVibrationCauses(context: FaultContext) -> [PossibleCause] {
        [
            PossibleCause(
                title: "Déséquilibre des pneus",
                description: "Des vibrations peuvent être causées par un déséquilibre ou une usure irrégulière des pneus.",
                probability: 0.40,
                partIds: ["pneus", "jantes"],
                animationType: .vibration,
                diagnosticSteps: [
                    DiagnosticStep(title: "Vérifier l'usure des pneus", description: "Inspecter visuellement"),
                    DiagnosticStep(title: "Contrôler l'équilibrage", description: "Faire équilibrer les roues"),
                    DiagnosticStep(title: "Vérifier la géométrie", description: "Contrôler le parallélisme")
                ],
                shortTermActions: ["Réduire la vitesse", "Vérifier la pression"],
                longTermActions: ["Équilibrer les roues", "Remplacer les pneus si nécessaire"],
                urgency: .medium
            ),
            PossibleCause(
                title: "Problème de transmission",
                description: "Des vibrations peuvent provenir d'un problème de transmission ou d'embrayage.",
                probability: 0.30,
                partIds: ["embrayage", "transmission"],
                animationType: .vibration,
                diagnosticSteps: [
                    DiagnosticStep(title: "Tester l'embrayage", description: "Vérifier le point de patinage"),
                    DiagnosticStep(title: "Contrôler la transmission", description: "Tester tous les rapports"),
                    DiagnosticStep(title: "Vérifier les supports moteur", description: "Inspecter les silent-blocs")
                ],
                shortTermActions: ["Éviter les accélérations brusques", "Réduire la charge"],
                longTermActions: ["Réparer ou remplacer l'embrayage", "Réviser la transmission"],
                urgency: .high
            )
        ]
    }
    
    // MARK: - Smoke Causes
    private func generateSmokeCauses(context: FaultContext) -> [PossibleCause] {
        [
            PossibleCause(
                title: "Fumée bleue - Consommation d'huile",
                description: "La fumée bleue indique une consommation excessive d'huile, souvent due à l'usure des segments ou des guides de soupapes.",
                probability: 0.45,
                partIds: ["segments-pistons", "guides-soupapes"],
                animationType: .smoke,
                diagnosticSteps: [
                    DiagnosticStep(title: "Vérifier la consommation d'huile", description: "Mesurer entre deux vidanges"),
                    DiagnosticStep(title: "Test de compression", description: "Vérifier la compression des cylindres"),
                    DiagnosticStep(title: "Inspecter les soupapes", description: "Contrôler les guides")
                ],
                shortTermActions: ["Surveiller le niveau d'huile", "Vérifier régulièrement"],
                longTermActions: ["Remplacer les segments", "Réviser les soupapes"],
                urgency: .high
            ),
            PossibleCause(
                title: "Fumée blanche - Refroidissement",
                description: "La fumée blanche peut indiquer une entrée de liquide de refroidissement dans les cylindres.",
                probability: 0.35,
                partIds: ["joint-culasse", "radiateur"],
                animationType: .smoke,
                diagnosticSteps: [
                    DiagnosticStep(title: "Vérifier le niveau de liquide", description: "Contrôler la baisse"),
                    DiagnosticStep(title: "Test de compression", description: "Détecter une fuite"),
                    DiagnosticStep(title: "Inspecter le joint de culasse", description: "Rechercher des signes de fuite")
                ],
                shortTermActions: ["Surveiller le niveau", "Éviter la surchauffe"],
                longTermActions: ["Remplacer le joint de culasse", "Réviser le moteur"],
                urgency: .critical
            ),
            PossibleCause(
                title: "Fumée noire - Mélange trop riche",
                description: "La fumée noire indique un mélange air/carburant trop riche, souvent dû à un problème d'injection.",
                probability: 0.20,
                partIds: ["injecteurs", "sonde-lambda"],
                animationType: .smoke,
                diagnosticSteps: [
                    DiagnosticStep(title: "Lire les codes défaut", description: "Utiliser un outil de diagnostic"),
                    DiagnosticStep(title: "Vérifier les injecteurs", description: "Tester le débit"),
                    DiagnosticStep(title: "Contrôler la sonde lambda", description: "Vérifier le signal")
                ],
                shortTermActions: ["Réduire la charge", "Vérifier le filtre à air"],
                longTermActions: ["Nettoyer ou remplacer les injecteurs", "Remplacer la sonde lambda"],
                urgency: .medium
            )
        ]
    }
    
    // MARK: - Other Symptom Generators
    private func generateSmellCauses(context: FaultContext) -> [PossibleCause] {
        [
            PossibleCause(
                title: "Odeur de brûlé - Freins",
                description: "Une odeur de brûlé peut indiquer des freins qui chauffent excessivement.",
                probability: 0.50,
                partIds: ["plaquettes-freins", "disques-freins"],
                animationType: .none,
                diagnosticSteps: [
                    DiagnosticStep(title: "Vérifier les freins", description: "Inspecter l'usure"),
                    DiagnosticStep(title: "Contrôler la température", description: "Vérifier après utilisation")
                ],
                shortTermActions: ["Laisser refroidir", "Éviter les freinages répétés"],
                longTermActions: ["Remplacer les plaquettes", "Vérifier les disques"],
                urgency: .high
            )
        ]
    }
    
    private func generateOverheatingCauses(context: FaultContext) -> [PossibleCause] {
        [
            PossibleCause(
                title: "Problème de radiateur",
                description: "La surchauffe peut être causée par un radiateur bouché ou une fuite dans le circuit de refroidissement.",
                probability: 0.40,
                partIds: ["radiateur", "thermostat", "pompe-eau"],
                animationType: .leak,
                diagnosticSteps: [
                    DiagnosticStep(title: "Vérifier le niveau de liquide", description: "Contrôler régulièrement"),
                    DiagnosticStep(title: "Inspecter le radiateur", description: "Rechercher des fuites"),
                    DiagnosticStep(title: "Tester le thermostat", description: "Vérifier l'ouverture")
                ],
                shortTermActions: ["Arrêter le moteur", "Laisser refroidir"],
                longTermActions: ["Nettoyer le radiateur", "Remplacer si nécessaire"],
                urgency: .critical
            )
        ]
    }
    
    private func generatePowerLossCauses(context: FaultContext) -> [PossibleCause] {
        [
            PossibleCause(
                title: "Filtre à air encrassé",
                description: "Un filtre à air sale réduit l'admission d'air et diminue les performances.",
                probability: 0.35,
                partIds: ["filtre-air"],
                animationType: .none,
                diagnosticSteps: [
                    DiagnosticStep(title: "Inspecter le filtre", description: "Vérifier l'état"),
                    DiagnosticStep(title: "Tester les performances", description: "Comparer avant/après")
                ],
                shortTermActions: ["Nettoyer si possible", "Réduire la charge"],
                longTermActions: ["Remplacer le filtre", "Vérifier le système d'admission"],
                urgency: .low
            )
        ]
    }
    
    private func generateHardStartCauses(context: FaultContext) -> [PossibleCause] {
        [
            PossibleCause(
                title: "Batterie défaillante",
                description: "Une batterie faible ou défectueuse peut causer des difficultés de démarrage.",
                probability: 0.45,
                partIds: ["batterie", "alternateur"],
                animationType: .none,
                diagnosticSteps: [
                    DiagnosticStep(title: "Tester la tension", description: "Vérifier la charge"),
                    DiagnosticStep(title: "Contrôler l'alternateur", description: "Tester la charge"),
                    DiagnosticStep(title: "Inspecter les bornes", description: "Vérifier les connexions")
                ],
                shortTermActions: ["Recharger la batterie", "Vérifier les connexions"],
                longTermActions: ["Remplacer la batterie", "Vérifier l'alternateur"],
                urgency: .high
            )
        ]
    }
    
    private func generateGenericCauses(context: FaultContext) -> [PossibleCause] {
        [
            PossibleCause(
                title: "Diagnostic général requis",
                description: "Un diagnostic approfondi est nécessaire pour identifier la cause exacte.",
                probability: 0.50,
                partIds: [],
                animationType: .none,
                diagnosticSteps: [
                    DiagnosticStep(title: "Lecture des codes défaut", description: "Utiliser un outil de diagnostic"),
                    DiagnosticStep(title: "Inspection visuelle", description: "Examiner le moteur"),
                    DiagnosticStep(title: "Tests fonctionnels", description: "Tester les systèmes")
                ],
                shortTermActions: ["Surveiller les symptômes", "Éviter la surcharge"],
                longTermActions: ["Consulter un professionnel", "Effectuer un diagnostic complet"],
                urgency: .medium
            )
        ]
    }
}

