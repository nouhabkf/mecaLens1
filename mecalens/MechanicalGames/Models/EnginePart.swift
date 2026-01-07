//
//  EnginePart.swift
//  mecaLens1
//
//  Modèle pour les pièces du moteur
//

import Foundation
import SwiftUI

struct EnginePart: Identifiable, Hashable {
    let id: String
    let name: String
    let frenchName: String
    let function: String
    let icon: String
    let category: PartCategory
    let correctPosition: CGPoint // Position correcte dans le moteur (0-1, normalisé)
    let assemblyOrder: Int // Ordre d'assemblage (1, 2, 3...)
    let connectedParts: [String] // IDs des pièces qui doivent être montées avant
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: EnginePart, rhs: EnginePart) -> Bool {
        lhs.id == rhs.id
    }
    
    enum PartCategory {
        case block
        case piston
        case crankshaft
        case valves
        case ignition
        case cooling
        
        var color: Color {
            switch self {
            case .block: return .gray
            case .piston: return .blue
            case .crankshaft: return .orange
            case .valves: return .green
            case .ignition: return .yellow
            case .cooling: return .cyan
            }
        }
    }
}

// MARK: - Engine Assembly Data
struct EngineAssemblyData {
    static let parts: [EnginePart] = [
        EnginePart(
            id: "block",
            name: "Engine Block",
            frenchName: "Bloc moteur",
            function: "Carcasse principale qui contient tous les composants",
            icon: "square.fill",
            category: .block,
            correctPosition: CGPoint(x: 0.5, y: 0.5),
            assemblyOrder: 1,
            connectedParts: []
        ),
        EnginePart(
            id: "crankshaft",
            name: "Crankshaft",
            frenchName: "Vilebrequin",
            function: "Transforme le mouvement linéaire des pistons en rotation",
            icon: "arrow.triangle.2.circlepath",
            category: .crankshaft,
            correctPosition: CGPoint(x: 0.5, y: 0.6),
            assemblyOrder: 2,
            connectedParts: ["block"]
        ),
        EnginePart(
            id: "piston1",
            name: "Piston",
            frenchName: "Piston",
            function: "Se déplace dans le cylindre pour comprimer le mélange air/carburant",
            icon: "circle.fill",
            category: .piston,
            correctPosition: CGPoint(x: 0.35, y: 0.4),
            assemblyOrder: 3,
            connectedParts: ["crankshaft"]
        ),
        EnginePart(
            id: "connecting_rod",
            name: "Connecting Rod",
            frenchName: "Bielle",
            function: "Relie le piston au vilebrequin pour transmettre la force",
            icon: "rectangle.fill",
            category: .piston,
            correctPosition: CGPoint(x: 0.4, y: 0.5),
            assemblyOrder: 4,
            connectedParts: ["piston1", "crankshaft"]
        ),
        EnginePart(
            id: "cylinder_head",
            name: "Cylinder Head",
            frenchName: "Culasse",
            function: "Ferme le haut du cylindre et contient les soupapes",
            icon: "hexagon.fill",
            category: .block,
            correctPosition: CGPoint(x: 0.5, y: 0.3),
            assemblyOrder: 5,
            connectedParts: ["piston1", "connecting_rod"]
        ),
        EnginePart(
            id: "intake_valve",
            name: "Intake Valve",
            frenchName: "Soupape d'admission",
            function: "Permet l'entrée du mélange air/carburant dans le cylindre",
            icon: "arrow.down.circle.fill",
            category: .valves,
            correctPosition: CGPoint(x: 0.42, y: 0.32),
            assemblyOrder: 6,
            connectedParts: ["cylinder_head"]
        ),
        EnginePart(
            id: "exhaust_valve",
            name: "Exhaust Valve",
            frenchName: "Soupape d'échappement",
            function: "Permet la sortie des gaz brûlés du cylindre",
            icon: "arrow.up.circle.fill",
            category: .valves,
            correctPosition: CGPoint(x: 0.58, y: 0.32),
            assemblyOrder: 7,
            connectedParts: ["cylinder_head"]
        ),
        EnginePart(
            id: "spark_plug",
            name: "Spark Plug",
            frenchName: "Bougie d'allumage",
            function: "Génère l'étincelle pour enflammer le mélange air/carburant",
            icon: "bolt.fill",
            category: .ignition,
            correctPosition: CGPoint(x: 0.5, y: 0.35),
            assemblyOrder: 8,
            connectedParts: ["cylinder_head"]
        )
    ]
}

