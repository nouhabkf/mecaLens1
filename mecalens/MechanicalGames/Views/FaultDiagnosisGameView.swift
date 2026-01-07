//
//  FaultDiagnosisGameView.swift
//  mecaLens1
//
//  Jeu de détection de pannes avec dialogue IA
//

import SwiftUI

struct FaultDiagnosisGameView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @StateObject private var aiService = GameAIService.shared
    @State private var currentScenario: FaultScenario?
    @State private var conversationHistory: [(String, String)] = [] // (question, réponse)
    @State private var userQuestion = ""
    @State private var showProposeFault = false
    @State private var proposedFault = ""
    @State private var showResult = false
    @State private var isCorrect = false
    @State private var score = 0
    @State private var scenariosPlayed = 0
    @State private var correctDiagnoses = 0
    @State private var isLoadingResponse = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                if let scenario = currentScenario {
                    VStack(spacing: 0) {
                        // Header
                        scenarioHeader(scenario)
                        
                        // Zone de conversation
                        conversationArea
                        
                        // Input
                        questionInput
                    }
                } else {
                    ScrollView {
                        scenarioSelectionView
                    }
                }
            }
            .navigationTitle("Détection de Pannes")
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
            .sheet(isPresented: $showProposeFault) {
                ProposeFaultSheet(
                    scenario: currentScenario,
                    onPropose: { fault in
                        proposedFault = fault
                        checkDiagnosis(fault: fault)
                    }
                )
                .environmentObject(theme)
            }
            .alert(isCorrect ? "Correct !" : "Incorrect", isPresented: $showResult) {
                Button("Nouveau scénario") {
                    loadNewScenario()
                }
                Button("Voir l'explication") {
                    showProposeFault = true
                }
            } message: {
                Text(isCorrect ? 
                     "Bravo ! Vous avez identifié la panne correctement." :
                     "Ce n'est pas la bonne réponse. Réessayez ou demandez plus d'informations.")
            }
            .onAppear {
                loadNewScenario()
            }
        }
    }
    
    // MARK: - Scenario Selection
    private var scenarioSelectionView: some View {
        VStack(spacing: 20) {
            Text("Sélectionnez un scénario")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(theme.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.top)
            
            ForEach(FaultScenariosData.scenarios) { scenario in
                ScenarioCard(scenario: scenario) {
                    currentScenario = scenario
                    conversationHistory = []
                    userQuestion = ""
                }
                .environmentObject(theme)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Scenario Header
    private func scenarioHeader(_ scenario: FaultScenario) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Scénario")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(theme.textSecondary)
                    
                    Text(scenario.title)
                        .font(.headline)
                        .foregroundColor(theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.body)
                            .imageScale(.medium)
                        Text("\(score)")
                            .font(.headline)
                            .fontWeight(.bold)
                    }
                    
                    Text("Réussis: \(correctDiagnoses)")
                        .font(.caption)
                        .foregroundColor(theme.textSecondary)
                }
            }
            
            Text(scenario.description)
                .font(.subheadline)
                .foregroundColor(theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.cardColor)
                .cornerRadius(10)
            
            // Symptômes
            VStack(alignment: .leading, spacing: 8) {
                Text("Symptômes observés:")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(theme.textPrimary)
                
                ForEach(scenario.symptoms, id: \.self) { symptom in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundColor(.orange)
                            .font(.caption)
                            .imageScale(.small)
                        Text(symptom)
                            .font(.caption)
                            .foregroundColor(theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.orange.opacity(0.1))
            .cornerRadius(10)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.cardColor)
    }
    
    // MARK: - Conversation Area
    private var conversationArea: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Message d'accueil
                    if conversationHistory.isEmpty {
                        WelcomeMessage()
                            .environmentObject(theme)
                    }
                    
                    // Historique de conversation
                    ForEach(Array(conversationHistory.enumerated()), id: \.offset) { index, item in
                        ConversationBubble(question: item.0, answer: item.1)
                            .environmentObject(theme)
                            .id(index)
                    }
                    
                    if isLoadingResponse {
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Le véhicule réfléchit...")
                                .font(.caption)
                                .foregroundColor(theme.textSecondary)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(theme.cardColor)
                        .cornerRadius(12)
                    }
                }
                .padding()
            }
            .onChange(of: conversationHistory.count) { _ in
                if let lastIndex = conversationHistory.indices.last {
                    withAnimation {
                        proxy.scrollTo(lastIndex, anchor: .bottom)
                    }
                }
            }
        }
    }
    
    // MARK: - Question Input
    private var questionInput: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                TextField("Posez une question...", text: $userQuestion, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(1...4)
                
                Button {
                    askQuestion()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .font(.body)
                        .imageScale(.medium)
                        .foregroundColor(.white)
                        .frame(minWidth: 44, minHeight: 44)
                        .background(theme.primaryColor)
                        .cornerRadius(12)
                }
                .disabled(userQuestion.trimmingCharacters(in: .whitespaces).isEmpty || isLoadingResponse)
            }
            
            VStack(spacing: 12) {
                Button {
                    showProposeFault = true
                } label: {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .font(.body)
                            .imageScale(.medium)
                        Text("Proposer un diagnostic")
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
                
                Button {
                    loadNewScenario()
                } label: {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                            .font(.body)
                            .imageScale(.medium)
                        Text("Nouveau scénario")
                            .font(.body)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(theme.primaryColor)
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .background(theme.primaryColor.opacity(0.15))
                    .cornerRadius(10)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(theme.cardColor)
    }
    
    // MARK: - Functions
    private func askQuestion() {
        guard let scenario = currentScenario,
              !userQuestion.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        let question = userQuestion.trimmingCharacters(in: .whitespaces)
        conversationHistory.append((question, ""))
        isLoadingResponse = true
        
        Task {
            let response = await aiService.respondToDiagnosisQuestion(
                scenario: scenario.description + "\nSymptômes: " + scenario.symptoms.joined(separator: ", "),
                conversationHistory: Array(conversationHistory.dropLast()),
                currentQuestion: question
            )
            
            isLoadingResponse = false
            if let lastIndex = conversationHistory.indices.last {
                conversationHistory[lastIndex] = (question, response)
            }
        }
        
        userQuestion = ""
    }
    
    private func checkDiagnosis(fault: String) {
        guard let scenario = currentScenario else { return }
        
        isCorrect = fault.lowercased().contains(scenario.correctFault.lowercased()) ||
                   scenario.correctFault.lowercased().contains(fault.lowercased())
        
        if isCorrect {
            score += scenario.difficulty.points
            correctDiagnoses += 1
        }
        
        showResult = true
    }
    
    private func loadNewScenario() {
        let availableScenarios = FaultScenariosData.scenarios.filter { $0.id != currentScenario?.id }
        currentScenario = availableScenarios.randomElement() ?? FaultScenariosData.scenarios.randomElement()
        conversationHistory = []
        userQuestion = ""
        scenariosPlayed += 1
    }
}

// MARK: - Scenario Card
struct ScenarioCard: View {
    @EnvironmentObject var theme: ThemeManager
    let scenario: FaultScenario
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(scenario.title)
                        .font(.headline)
                        .foregroundColor(theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Spacer()
                    
                    Label("\(scenario.difficulty.points) pts", systemImage: "star.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
                
                Text(scenario.description)
                    .font(.subheadline)
                    .foregroundColor(theme.textSecondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                
                HStack {
                    ForEach(scenario.symptoms.prefix(2), id: \.self) { symptom in
                        Label(symptom, systemImage: "exclamationmark.circle.fill")
                            .font(.caption)
                            .foregroundColor(.orange)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.orange.opacity(0.15))
                            .cornerRadius(8)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.cardColor)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.orange.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Welcome Message
struct WelcomeMessage: View {
    @EnvironmentObject var theme: ThemeManager
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "car.fill")
                .font(.system(size: 24))
                .imageScale(.large)
                .foregroundColor(theme.primaryColor)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Bonjour, je suis votre véhicule")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(theme.textPrimary)
                
                Text("Posez-moi des questions pour diagnostiquer le problème.")
                    .font(.caption)
                    .foregroundColor(theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.cardColor)
        .cornerRadius(12)
    }
}

// MARK: - Conversation Bubble
struct ConversationBubble: View {
    @EnvironmentObject var theme: ThemeManager
    
    let question: String
    let answer: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Question utilisateur (à droite)
            HStack {
                Spacer()
                Text(question)
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .padding()
                    .background(theme.primaryColor)
                    .cornerRadius(16, corners: [.topLeft, .topRight, .bottomLeft])
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            // Réponse véhicule (à gauche)
            HStack {
                Image(systemName: "car.fill")
                    .foregroundColor(theme.primaryColor)
                    .font(.body)
                    .imageScale(.medium)
                
                Text(answer)
                    .font(.subheadline)
                    .foregroundColor(theme.textPrimary)
                    .padding()
                    .background(theme.cardColor)
                    .cornerRadius(16, corners: [.topLeft, .topRight, .bottomRight])
                    .fixedSize(horizontal: false, vertical: true)
                
                Spacer()
            }
        }
    }
}

// MARK: - Propose Fault Sheet
struct ProposeFaultSheet: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    let scenario: FaultScenario?
    let onPropose: (String) -> Void
    
    @State private var proposedFault = ""
    @State private var showExplanation = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Quelle est votre diagnostic ?")
                        .font(.headline)
                        .foregroundColor(theme.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.top)
                    
                    TextField("Ex: Batterie déchargée", text: $proposedFault)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal)
                    
                    if let scenario = scenario {
                        Button {
                            onPropose(proposedFault)
                            showExplanation = true
                        } label: {
                            Text("Valider")
                                .font(.body)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(theme.accentGradient)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        .disabled(proposedFault.isEmpty)
                        
                        if showExplanation {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Explication")
                                    .font(.headline)
                                    .foregroundColor(theme.textPrimary)
                                
                                Text(scenario.explanation)
                                    .font(.body)
                                    .foregroundColor(theme.textSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                                
                                Divider()
                                
                                Text("Panne correcte: \(scenario.correctFault)")
                                    .font(.body)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.green)
                            }
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(theme.cardColor)
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Diagnostic")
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

// MARK: - Note: Les extensions cornerRadius et RoundedCorner sont définies dans Components.swift

