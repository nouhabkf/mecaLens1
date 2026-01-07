//
//  ElectricalCircuitGameView.swift
//  mecaLens1
//
//  Jeu de circuit électrique interactif
//

import SwiftUI

struct ElectricalCircuitGameView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @StateObject private var aiService = GameAIService.shared
    @State private var components: [CircuitComponent] = []
    @State private var connections: [(String, String)] = [] // (from, to)
    @State private var selectedComponent: CircuitComponent?
    @State private var draggedComponent: CircuitComponent?
    @State private var showComponentInfo = false
    @State private var showAnalysis = false
    @State private var analysisText = ""
    @State private var circuitWorking = false
    @State private var currentFlow: [String] = []
    @State private var voltage = 0.0
    @State private var score = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        // Header
                        circuitHeader
                        
                        // Zone de circuit
                        circuitCanvas
                        
                        // Composants disponibles
                        componentsPalette
                        
                        // Boutons d'action
                        actionButtons
                    }
                }
            }
            .navigationTitle("Circuit Électrique")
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
            .sheet(isPresented: $showComponentInfo) {
                if let component = selectedComponent {
                    ComponentInfoSheet(component: component)
                        .environmentObject(theme)
                }
            }
            .alert("Analyse du circuit", isPresented: $showAnalysis) {
                Button("OK") {}
            } message: {
                Text(analysisText)
            }
            .onAppear {
                initializeComponents()
            }
        }
    }
    
    // MARK: - Circuit Header
    private var circuitHeader: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Circuit Électrique")
                        .font(.headline)
                        .foregroundColor(theme.textPrimary)
                    
                    Text("Connectez les composants pour créer un circuit fonctionnel")
                        .font(.caption)
                        .foregroundColor(theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack {
                        Image(systemName: "bolt.fill")
                            .foregroundColor(.yellow)
                            .font(.body)
                            .imageScale(.medium)
                        Text("\(voltage, specifier: "%.1f")V")
                            .font(.body)
                            .fontWeight(.bold)
                            .foregroundColor(theme.textPrimary)
                    }
                    
                    Text("Score: \(score)")
                        .font(.caption)
                        .foregroundColor(theme.textSecondary)
                }
            }
            
            // Indicateur de fonctionnement
            HStack {
                Circle()
                    .fill(circuitWorking ? Color.green : Color.red)
                    .frame(width: 12, height: 12)
                Text(circuitWorking ? "Circuit actif" : "Circuit inactif")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(circuitWorking ? .green : .red)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(theme.cardColor)
    }
    
    // MARK: - Circuit Canvas
    private var circuitCanvas: some View {
        GeometryReader { geometry in
            ZStack {
                // Fond
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.gray.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(theme.borderColor, lineWidth: 2)
                    )
                
                // Composants placés
                ForEach(components.filter { $0.isPlaced }) { component in
                    ComponentView(component: component, isSelected: selectedComponent?.id == component.id)
                        .position(component.position)
                        .onTapGesture {
                            selectedComponent = component
                            showComponentInfo = true
                        }
                        .onDrag {
                            draggedComponent = component
                            return NSItemProvider(object: component.id as NSString)
                        } preview: {
                            ComponentView(component: component, isSelected: false)
                        }
                }
                
                // Connexions (fils)
                ForEach(connections, id: \.0) { connection in
                    if let from = components.first(where: { $0.id == connection.0 }),
                       let to = components.first(where: { $0.id == connection.1 }) {
                        ConnectionLine(from: from.position, to: to.position, isActive: circuitWorking)
                    }
                }
                
                // Flux de courant (animation)
                if circuitWorking && !currentFlow.isEmpty {
                    ForEach(Array(currentFlow.enumerated()), id: \.offset) { index, _ in
                        if index < connections.count {
                            let connection = connections[index]
                            if let from = components.first(where: { $0.id == connection.0 }),
                               let to = components.first(where: { $0.id == connection.1 }) {
                                CurrentFlow(from: from.position, to: to.position)
                                    .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: currentFlow)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onDrop(of: [.text], delegate: CircuitDropDelegate(
                component: draggedComponent,
                geometry: geometry,
                onDrop: { component, position in
                    placeComponent(component, at: position)
                }
            ))
        }
        .frame(minHeight: 250)
        .frame(maxHeight: 400)
        .padding(.horizontal)
        .padding(.vertical)
    }
    
    // MARK: - Components Palette
    private var componentsPalette: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(defaultComponents) { component in
                    ComponentCard(component: component) {
                        addComponent(component)
                    }
                    .environmentObject(theme)
                }
            }
            .padding(.horizontal)
        }
        .frame(minHeight: 100)
        .frame(maxHeight: 120)
    }
    
    // MARK: - Action Buttons
    private var actionButtons: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Button {
                    testCircuit()
                } label: {
                    HStack {
                        Image(systemName: "bolt.fill")
                            .font(.body)
                            .imageScale(.medium)
                        Text("Tester le circuit")
                            .font(.body)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(theme.primaryColor)
                    .cornerRadius(10)
                }
                
                Button {
                    analyzeCircuit()
                } label: {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .font(.body)
                            .imageScale(.medium)
                        Text("Analyser")
                            .font(.body)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(theme.primaryColor)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(theme.primaryColor.opacity(0.15))
                    .cornerRadius(10)
                }
            }
            
            Button {
                resetCircuit()
            } label: {
                HStack {
                    Image(systemName: "arrow.clockwise")
                        .font(.body)
                        .imageScale(.medium)
                    Text("Réinitialiser")
                        .font(.body)
                        .fontWeight(.medium)
                }
                .foregroundColor(theme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(theme.surfaceColor)
                .cornerRadius(10)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(theme.cardColor)
    }
    
    // MARK: - Default Components
    private var defaultComponents: [CircuitComponent] {
        [
            CircuitComponent(id: "battery", name: "Batterie", icon: "battery.100.bolt", type: .power, voltage: 12.0),
            CircuitComponent(id: "bulb", name: "Ampoule", icon: "lightbulb.fill", type: .load, voltage: 0),
            CircuitComponent(id: "fuse", name: "Fusible", icon: "rectangle.split.2x1.fill", type: .protection, voltage: 0),
            CircuitComponent(id: "switch", name: "Interrupteur", icon: "switch.2", type: .control, voltage: 0),
            CircuitComponent(id: "relay", name: "Relais", icon: "rectangle.stack.badge.plus", type: .control, voltage: 0)
        ]
    }
    
    // MARK: - Functions
    private func initializeComponents() {
        components = []
        connections = []
        circuitWorking = false
        voltage = 0
    }
    
    private func addComponent(_ component: CircuitComponent) {
        var newComponent = component
        newComponent.position = CGPoint(x: 200, y: 175) // Position par défaut
        newComponent.isPlaced = true
        components.append(newComponent)
    }
    
    private func placeComponent(_ component: CircuitComponent, at position: CGPoint) {
        if let index = components.firstIndex(where: { $0.id == component.id }) {
            components[index].position = position
        }
    }
    
    private func testCircuit() {
        // Vérifier si le circuit est complet
        let battery = components.first(where: { $0.type == .power })
        let load = components.first(where: { $0.type == .load })
        
        guard let battery = battery, let load = load else {
            circuitWorking = false
            voltage = 0
            return
        }
        
        // Vérifier les connexions
        let hasPath = checkPath(from: battery.id, to: load.id)
        
        if hasPath {
            circuitWorking = true
            voltage = battery.voltage
            currentFlow = connections.map { $0.0 }
            score += 10
        } else {
            circuitWorking = false
            voltage = 0
        }
    }
    
    private func checkPath(from: String, to: String) -> Bool {
        // Algorithme simple de recherche de chemin
        var visited = Set<String>()
        var queue = [from]
        
        while !queue.isEmpty {
            let current = queue.removeFirst()
            if current == to { return true }
            if visited.contains(current) { continue }
            visited.insert(current)
            
            for connection in connections {
                if connection.0 == current {
                    queue.append(connection.1)
                } else if connection.1 == current {
                    queue.append(connection.0)
                }
            }
        }
        
        return false
    }
    
    private func analyzeCircuit() {
        let componentNames = components.map { $0.name }
        
        Task {
            let problem = circuitWorking ? "Circuit fonctionne correctement" : "Le courant ne passe pas"
            
            analysisText = await aiService.analyzeCircuit(
                components: componentNames,
                connections: connections,
                problem: problem
            ) ?? "Analysez les connexions et assurez-vous que tous les composants sont correctement branchés."
            
            showAnalysis = true
        }
    }
    
    private func resetCircuit() {
        components = []
        connections = []
        circuitWorking = false
        voltage = 0
        currentFlow = []
    }
}

// MARK: - Circuit Component
struct CircuitComponent: Identifiable {
    let id: String
    let name: String
    let icon: String
    let type: ComponentType
    var voltage: Double
    var position: CGPoint = CGPoint(x: 100, y: 100)
    var isPlaced: Bool = false
    
    enum ComponentType {
        case power    // Batterie
        case load     // Ampoule
        case protection // Fusible
        case control  // Interrupteur, relais
        
        var color: Color {
            switch self {
            case .power: return .yellow
            case .load: return .white
            case .protection: return .orange
            case .control: return .blue
            }
        }
    }
}

// MARK: - Component View
struct ComponentView: View {
    let component: CircuitComponent
    let isSelected: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .fill(component.type.color.opacity(0.3))
                .frame(width: 50, height: 50)
                .overlay(
                    Circle()
                        .stroke(isSelected ? Color.blue : component.type.color, lineWidth: isSelected ? 3 : 2)
                )
            
            Image(systemName: component.icon)
                .font(.system(size: 24))
                .imageScale(.medium)
                .foregroundColor(component.type.color)
        }
        .shadow(radius: 3)
    }
}

// MARK: - Component Card
struct ComponentCard: View {
    @EnvironmentObject var theme: ThemeManager
    let component: CircuitComponent
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: component.icon)
                    .font(.system(size: 28))
                    .imageScale(.medium)
                    .foregroundColor(component.type.color)
                
                Text(component.name)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(theme.textPrimary)
                    .lineLimit(1)
            }
            .frame(minWidth: 70)
            .padding()
            .background(theme.cardColor)
            .cornerRadius(10)
        }
    }
}

// MARK: - Connection Line
struct ConnectionLine: View {
    let from: CGPoint
    let to: CGPoint
    let isActive: Bool
    
    var body: some View {
        Path { path in
            path.move(to: from)
            path.addLine(to: to)
        }
        .stroke(isActive ? Color.green : Color.gray, lineWidth: 3)
    }
}

// MARK: - Current Flow (Animation)
struct CurrentFlow: View {
    let from: CGPoint
    let to: CGPoint
    
    @State private var progress: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                let start = from
                let end = to
                path.move(to: start)
                
                let currentX = start.x + (end.x - start.x) * progress
                let currentY = start.y + (end.y - start.y) * progress
                path.addLine(to: CGPoint(x: currentX, y: currentY))
            }
            .stroke(Color.yellow, lineWidth: 4)
            .onAppear {
                withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) {
                    progress = 1
                }
            }
        }
    }
}

// MARK: - Drop Delegate
struct CircuitDropDelegate: DropDelegate {
    let component: CircuitComponent?
    let geometry: GeometryProxy
    let onDrop: (CircuitComponent, CGPoint) -> Void
    
    func performDrop(info: DropInfo) -> Bool {
        guard let component = component else { return false }
        onDrop(component, info.location)
        return true
    }
}

// MARK: - Component Info Sheet
struct ComponentInfoSheet: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    let component: CircuitComponent
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .fill(component.type.color.opacity(0.2))
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: component.icon)
                            .font(.system(size: 40))
                            .imageScale(.large)
                            .foregroundColor(component.type.color)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(component.name)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        
                        Text(componentTypeDescription(component.type))
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                    }
                }
                
                Divider()
                
                Text(componentDescription(component))
                    .font(.system(size: 16))
                    .foregroundColor(theme.textSecondary)
                
                Spacer()
            }
            .padding(20)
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
    
    private func componentTypeDescription(_ type: CircuitComponent.ComponentType) -> String {
        switch type {
        case .power: return "Source d'énergie"
        case .load: return "Consommateur"
        case .protection: return "Protection"
        case .control: return "Commande"
        }
    }
    
    private func componentDescription(_ component: CircuitComponent) -> String {
        switch component.type {
        case .power:
            return "La batterie fournit l'énergie électrique (12V) au circuit. Elle est la source d'alimentation de tout le système."
        case .load:
            return "L'ampoule consomme l'énergie électrique et la transforme en lumière. Elle doit être connectée entre la batterie et la masse."
        case .protection:
            return "Le fusible protège le circuit en cas de surintensité. Il doit être placé entre la batterie et les autres composants."
        case .control:
            return "L'interrupteur permet de contrôler le flux de courant. Quand il est fermé, le courant passe, sinon il est coupé."
        }
    }
}

