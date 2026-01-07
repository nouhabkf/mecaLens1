//
//  EngineAssemblyGameView.swift
//  mecaLens1
//
//  Jeu d'assemblage de moteur 2D interactif
//

import SwiftUI

struct EngineAssemblyGameView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @StateObject private var aiService = GameAIService.shared
    @State private var selectedPart: EnginePart?
    @State private var placedParts: [String: CGPoint] = [:] // partId -> position
    @State private var currentStep = 1
    @State private var showHint = false
    @State private var hintMessage = ""
    @State private var showPartInfo = false
    @State private var selectedPartInfo: EnginePart?
    @State private var gameMode: GameMode = .easy
    @State private var score = 0
    @State private var mistakes = 0
    @State private var isCompleted = false
    @State private var showSuccess = false
    @State private var draggedPartId: String?
    @State private var dragOffset = CGSize.zero
    
    enum GameMode {
        case easy, medium, expert
        
        var hasHints: Bool {
            self != .expert
        }
    }
    
    let allParts = EngineAssemblyData.parts
    var availableParts: [EnginePart] {
        allParts.filter { part in
            // Une pièce est disponible si toutes ses dépendances sont montées
            part.assemblyOrder == currentStep || placedParts.keys.contains(part.connectedParts.first ?? "")
        }.filter { !placedParts.keys.contains($0.id) }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        // Header avec score et mode
                        gameHeader
                        
                        if isCompleted {
                            successView
                        } else {
                            // Zone de jeu
                            gameArea
                            
                            // Pièces disponibles
                            partsInventory
                        }
                    }
                }
            }
            .navigationTitle("Assemblage Moteur")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(theme.textSecondary)
                            .imageScale(.medium)
                    }
                }
            }
            .sheet(isPresented: $showPartInfo) {
                if let part = selectedPartInfo {
                    PartInfoSheet(part: part)
                        .environmentObject(theme)
                }
            }
            .alert("Indice", isPresented: $showHint) {
                Button("OK") {}
            } message: {
                Text(hintMessage)
            }
        }
    }
    
    // MARK: - Game Header
    private var gameHeader: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Étape \(currentStep)/\(allParts.count)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(theme.textSecondary)
                    
                    ProgressView(value: Double(currentStep), total: Double(allParts.count))
                        .progressViewStyle(LinearProgressViewStyle(tint: theme.primaryColor))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.body)
                            .imageScale(.medium)
                        Text("\(score)")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(theme.textPrimary)
                    }
                    
                    Text("Erreurs: \(mistakes)")
                        .font(.caption)
                        .foregroundColor(mistakes > 0 ? .red : theme.textSecondary)
                }
            }
            
            // Mode sélection
            Picker("Mode", selection: $gameMode) {
                Text("Facile").tag(GameMode.easy)
                Text("Intermédiaire").tag(GameMode.medium)
                Text("Expert").tag(GameMode.expert)
            }
            .pickerStyle(.segmented)
            .onChange(of: gameMode) { _ in
                resetGame()
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(theme.cardColor)
    }
    
    // MARK: - Game Area (Moteur 2D)
    private var gameArea: some View {
        GeometryReader { geometry in
            ZStack {
                // Fond du moteur (schéma simplifié)
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.gray.opacity(0.2))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(theme.borderColor, lineWidth: 2)
                    )
                    .overlay {
                        // Indicateurs de zones
                        VStack {
                            Text("Zones d'assemblage")
                                .font(.system(size: 12))
                                .foregroundColor(theme.textSecondary)
                            Spacer()
                        }
                        .padding(8)
                    }
                
                // Pièces déjà placées
                ForEach(Array(placedParts.keys), id: \.self) { partId in
                    if let part = allParts.first(where: { $0.id == partId }),
                       let position = placedParts[partId] {
                        PartView(part: part, isPlaced: true)
                            .position(
                                x: geometry.size.width * position.x,
                                y: geometry.size.height * position.y
                            )
                            .scaleEffect(1.2)
                    }
                }
                
                // Zone de drop pour la pièce en cours
                if let selected = selectedPart {
                    Circle()
                        .stroke(theme.primaryColor, lineWidth: 3)
                        .fill(theme.primaryColor.opacity(0.1))
                        .frame(width: 80, height: 80)
                        .position(
                            x: geometry.size.width * selected.correctPosition.x,
                            y: geometry.size.height * selected.correctPosition.y
                        )
                        .overlay {
                            Text(selected.frenchName)
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(theme.primaryColor)
                                .multilineTextAlignment(.center)
                                .padding(4)
                                .background(theme.cardColor)
                                .cornerRadius(6)
                                .offset(y: -50)
                        }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onDrop(of: [.text], delegate: EngineDropDelegate(
                part: selectedPart,
                correctPosition: selectedPart?.correctPosition ?? CGPoint(x: 0.5, y: 0.5),
                geometry: geometry,
                onDrop: { part in
                    placePart(part)
                }
            ))
        }
        .frame(minHeight: 250)
        .frame(maxHeight: 400)
        .padding(.horizontal)
        .padding(.vertical)
    }
    
    // MARK: - Parts Inventory
    private var partsInventory: some View {
        VStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(availableParts.sorted(by: { $0.assemblyOrder < $1.assemblyOrder })) { part in
                        EnginePartCard(
                            part: part,
                            isSelected: selectedPart?.id == part.id,
                            canPlace: part.assemblyOrder == currentStep
                        ) {
                            selectedPart = part
                            showPartInfo = true
                            selectedPartInfo = part
                        } onDrag: {
                            selectedPart = part
                        }
                        .environmentObject(theme)
                    }
            }
            .padding(.horizontal)
        }
        .frame(minHeight: 100)
        .frame(maxHeight: 140)
            
            // Bouton indice
            if gameMode.hasHints, let currentPart = allParts.first(where: { $0.assemblyOrder == currentStep }) {
                Button {
                    Task {
                        hintMessage = await aiService.getEngineAssemblyHint(
                            currentPart: currentPart,
                            placedParts: Array(placedParts.keys),
                            error: nil
                        ) ?? "Glisse la pièce vers la zone indiquée."
                        showHint = true
                    }
                } label: {
                    HStack {
                        Image(systemName: "lightbulb.fill")
                            .font(.body)
                            .imageScale(.medium)
                        Text("Demander un indice")
                            .font(.body)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .background(Color.orange)
                    .cornerRadius(10)
                }
                .padding(.top, 8)
                .padding(.horizontal)
            }
        }
    }
    
    // MARK: - Success View
    private var successView: some View {
        VStack(spacing: 24) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .imageScale(.large)
                .foregroundColor(.green)
                .accessibilityLabel("Succès")
            
            Text("Moteur assemblé !")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(theme.textPrimary)
                .multilineTextAlignment(.center)
            
            Text("Score final: \(score) points")
                .font(.body)
                .foregroundColor(theme.textSecondary)
            
            Button {
                resetGame()
            } label: {
                Text("Rejouer")
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .background(theme.accentGradient)
                    .cornerRadius(12)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
    
    // MARK: - Game Logic
    private func placePart(_ part: EnginePart) {
        // Vérifier l'ordre
        guard part.assemblyOrder == currentStep else {
            mistakes += 1
            Task {
                hintMessage = await aiService.getEngineAssemblyHint(
                    currentPart: part,
                    placedParts: Array(placedParts.keys),
                    error: "Mauvais ordre d'assemblage"
                ) ?? "Cette pièce doit être montée plus tard."
                showHint = true
            }
            return
        }
        
        // Vérifier les dépendances
        if !part.connectedParts.isEmpty {
            let allConnected = part.connectedParts.allSatisfy { placedParts.keys.contains($0) }
            if !allConnected {
                mistakes += 1
                Task {
                    hintMessage = await aiService.getEngineAssemblyHint(
                        currentPart: part,
                        placedParts: Array(placedParts.keys),
                        error: "Pièces dépendantes non montées"
                    ) ?? "Certaines pièces doivent être montées avant."
                    showHint = true
                }
                return
            }
        }
        
        // Placer la pièce
        placedParts[part.id] = part.correctPosition
        score += 10
        currentStep += 1
        selectedPart = nil
        
        // Vérifier si terminé
        if currentStep > allParts.count {
            isCompleted = true
            score += 50 // Bonus de fin
        }
    }
    
    private func resetGame() {
        placedParts = [:]
        currentStep = 1
        score = 0
        mistakes = 0
        isCompleted = false
        selectedPart = nil
    }
}

// MARK: - Part Card
struct EnginePartCard: View {
    @EnvironmentObject var theme: ThemeManager
    
    let part: EnginePart
    let isSelected: Bool
    let canPlace: Bool
    let onTap: () -> Void
    let onDrag: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(part.category.color.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: part.icon)
                        .font(.system(size: 28))
                        .imageScale(.medium)
                        .foregroundColor(part.category.color)
                    
                    if !canPlace {
                        Circle()
                            .fill(Color.black.opacity(0.5))
                            .frame(width: 60, height: 60)
                        
                        Image(systemName: "lock.fill")
                            .foregroundColor(.white)
                            .imageScale(.medium)
                    }
                }
                
                Text(part.frenchName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(theme.textPrimary)
                    .lineLimit(1)
                    .multilineTextAlignment(.center)
            }
            .frame(minWidth: 80)
            .padding()
            .background(isSelected ? theme.primaryColor.opacity(0.2) : theme.cardColor)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? theme.primaryColor : Color.clear, lineWidth: 2)
            )
        }
        .disabled(!canPlace)
        .opacity(canPlace ? 1.0 : 0.5)
    }
}

// MARK: - Part View (pour le moteur)
struct PartView: View {
    let part: EnginePart
    let isPlaced: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .fill(part.category.color)
                .frame(width: 40, height: 40)
            
            Image(systemName: part.icon)
                .font(.system(size: 20))
                .imageScale(.medium)
                .foregroundColor(.white)
        }
        .shadow(radius: 3)
    }
}

// MARK: - Drop Delegate
struct EngineDropDelegate: DropDelegate {
    let part: EnginePart?
    let correctPosition: CGPoint
    let geometry: GeometryProxy
    let onDrop: (EnginePart) -> Void
    
    func dropEntered(info: DropInfo) {}
    
    func performDrop(info: DropInfo) -> Bool {
        guard let part = part else { return false }
        
        let dropLocation = info.location
        let targetX = geometry.size.width * correctPosition.x
        let targetY = geometry.size.height * correctPosition.y
        
        // Vérifier si le drop est proche de la position correcte (tolérance de 50px)
        let distance = sqrt(pow(dropLocation.x - targetX, 2) + pow(dropLocation.y - targetY, 2))
        
        if distance < 50 {
            onDrop(part)
            return true
        }
        
        return false
    }
}

// MARK: - Part Info Sheet
struct PartInfoSheet: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    let part: EnginePart
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .fill(part.category.color.opacity(0.2))
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: part.icon)
                            .font(.system(size: 40))
                            .imageScale(.large)
                            .foregroundColor(part.category.color)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(part.frenchName)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(theme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Text("Ordre: #\(part.assemblyOrder)")
                            .font(.subheadline)
                            .foregroundColor(theme.textSecondary)
                    }
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Fonction")
                        .font(.headline)
                        .foregroundColor(theme.textPrimary)
                    
                    Text(part.function)
                        .font(.body)
                        .foregroundColor(theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Détails")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                }
            }
        }
    }
}

