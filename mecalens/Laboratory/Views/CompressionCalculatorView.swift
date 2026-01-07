//
//  CompressionCalculatorView.swift
//  mecaLens1
//
//  Calculateur de compression moteur avec analyse IA
//

import SwiftUI

struct CompressionCalculatorView: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    @State private var engineType: EngineType = .essence
    @State private var numberOfCylinders: Int = 4
    @State private var compressionValues: [Double] = Array(repeating: 0, count: 8)
    @State private var unit: CompressionUnit = .bar
    @State private var showAnalysis = false
    @State private var aiAnalysis: String = ""
    @State private var isLoadingAI = false
    
    @StateObject private var calculator = CompressionCalculator()
    
    var analysis: CompressionAnalysis? {
        calculator.analyze(
            values: compressionValues.prefix(numberOfCylinders).map { $0 },
            engineType: engineType,
            unit: unit
        )
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        headerSection
                        
                        // Configuration
                        configurationSection
                        
                        // Inputs
                        compressionInputsSection
                        
                        // Results
                        if let analysis = analysis {
                            resultsSection(analysis)
                        }
                        
                        // AI Analysis
                        if showAnalysis {
                            aiAnalysisSection
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Compression Moteur")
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
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "gauge.high")
                .font(.system(size: 50))
                .foregroundColor(.red)
            Text("Évaluez l'état de votre moteur")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            Text("Entrez les valeurs de compression mesurées")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    private var configurationSection: some View {
        VStack(spacing: 16) {
            // Type moteur
            VStack(alignment: .leading, spacing: 8) {
                Text("Type de moteur")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                
                Picker("Type", selection: $engineType) {
                    Text("Essence").tag(EngineType.essence)
                    Text("Diesel").tag(EngineType.diesel)
                }
                .pickerStyle(.segmented)
            }
            
            // Nombre de cylindres
            VStack(alignment: .leading, spacing: 8) {
                Text("Nombre de cylindres")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                
                Picker("Cylindres", selection: $numberOfCylinders) {
                    ForEach([3, 4, 5, 6, 8, 10, 12], id: \.self) { count in
                        Text("\(count)").tag(count)
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: numberOfCylinders) { _ in
                    compressionValues = Array(repeating: 0, count: 12)
                }
            }
            
            // Unité
            VStack(alignment: .leading, spacing: 8) {
                Text("Unité de mesure")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                
                Picker("Unité", selection: $unit) {
                    Text("Bar").tag(CompressionUnit.bar)
                    Text("PSI").tag(CompressionUnit.psi)
                }
                .pickerStyle(.segmented)
            }
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    private var compressionInputsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Valeurs de compression")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(0..<numberOfCylinders, id: \.self) { index in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Cylindre \(index + 1)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(theme.textSecondary)
                        
                        TextField("0", value: $compressionValues[index], format: .number)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: compressionValues[index]) { _ in
                                showAnalysis = false
                            }
                    }
                }
            }
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    private func resultsSection(_ analysis: CompressionAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Analyse des résultats")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            // Moyenne
            HStack {
                VStack(alignment: .leading) {
                    Text("Compression moyenne")
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                    Text("\(analysis.average, specifier: "%.1f") \(unit.rawValue)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(analysis.status.color)
                }
                Spacer()
                Image(systemName: analysis.status.icon)
                    .font(.system(size: 30))
                    .foregroundColor(analysis.status.color)
            }
            .padding(16)
            .background(analysis.status.color.opacity(0.1))
            .cornerRadius(12)
            
            // Écart
            HStack {
                Text("Écart maximum")
                    .font(.system(size: 14))
                    .foregroundColor(theme.textSecondary)
                Spacer()
                Text("\(analysis.maxDifference, specifier: "%.1f") \(unit.rawValue)")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(analysis.maxDifference > analysis.maxAllowedDifference ? .red : .green)
            }
            .padding(12)
            .background(theme.surfaceColor)
            .cornerRadius(8)
            
            // Alertes
            if !analysis.alerts.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Alertes")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.textPrimary)
                    
                    ForEach(analysis.alerts, id: \.self) { alert in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                            Text(alert)
                                .font(.system(size: 14))
                                .foregroundColor(theme.textSecondary)
                        }
                    }
                }
                .padding(16)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(12)
            }
            
            // Cylindres défaillants
            if !analysis.failingCylinders.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Cylindres à vérifier")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.red)
                    
                    Text(analysis.failingCylinders.map { "Cylindre \($0 + 1)" }.joined(separator: ", "))
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                }
                .padding(16)
                .background(Color.red.opacity(0.1))
                .cornerRadius(12)
            }
            
            // Bouton analyse IA
            Button {
                Task {
                    await loadAIAnalysis(analysis: analysis)
                }
            } label: {
                HStack {
                    if isLoadingAI {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "sparkles")
                    }
                    Text(isLoadingAI ? "Analyse en cours..." : "Analyse IA détaillée")
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(theme.accentGradient)
                .cornerRadius(12)
            }
            .disabled(isLoadingAI)
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    private var aiAnalysisSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.blue)
                Text("Analyse IA")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(theme.textPrimary)
            }
            
            Text(aiAnalysis)
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
                .lineSpacing(4)
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    private func loadAIAnalysis(analysis: CompressionAnalysis) async {
        isLoadingAI = true
        showAnalysis = true
        
        let prompt = """
        Tu es un expert en mécanique automobile. Analyse ces résultats de compression moteur:
        
        Type: \(engineType.rawValue)
        Nombre de cylindres: \(numberOfCylinders)
        Compression moyenne: \(String(format: "%.1f", analysis.average)) \(unit.rawValue)
        Écart maximum: \(String(format: "%.1f", analysis.maxDifference)) \(unit.rawValue)
        Statut: \(analysis.status.description)
        Alertes: \(analysis.alerts.joined(separator: ", "))
        
        Explique:
        1. L'état général du moteur
        2. Les causes probables des problèmes détectés
        3. Les prochaines vérifications à effectuer
        4. Des conseils de maintenance
        
        Réponds en français, de manière claire et pédagogique (max 150 mots).
        """
        
        let result = await CompressionAIService.shared.analyze(prompt: prompt)
        if let analysis = result {
            aiAnalysis = analysis
        } else {
            aiAnalysis = "⚠️ Impossible de charger l'analyse IA. Vérifiez votre connexion internet et votre clé API DeepSeek dans les paramètres de l'application."
        }
        isLoadingAI = false
    }
}

// MARK: - Models
enum EngineType: String, CaseIterable {
    case essence = "Essence"
    case diesel = "Diesel"
}

enum CompressionUnit: String, CaseIterable {
    case bar = "bar"
    case psi = "PSI"
    
    func toBar(_ value: Double) -> Double {
        switch self {
        case .bar: return value
        case .psi: return value / 14.5038
        }
    }
}

struct CompressionAnalysis {
    let average: Double
    let maxDifference: Double
    let status: CompressionStatus
    let alerts: [String]
    let failingCylinders: [Int]
    let maxAllowedDifference: Double
}

enum CompressionStatus {
    case normal
    case low
    case critical
    
    var color: Color {
        switch self {
        case .normal: return .green
        case .low: return .orange
        case .critical: return .red
        }
    }
    
    var icon: String {
        switch self {
        case .normal: return "checkmark.circle.fill"
        case .low: return "exclamationmark.triangle.fill"
        case .critical: return "xmark.circle.fill"
        }
    }
    
    var description: String {
        switch self {
        case .normal: return "Normal"
        case .low: return "Faible"
        case .critical: return "Critique"
        }
    }
}

// MARK: - Calculator
class CompressionCalculator: ObservableObject {
    func analyze(values: [Double], engineType: EngineType, unit: CompressionUnit) -> CompressionAnalysis? {
        guard !values.isEmpty, values.allSatisfy({ $0 > 0 }) else { return nil }
        
        let valuesInBar = values.map { unit.toBar($0) }
        let average = valuesInBar.reduce(0, +) / Double(valuesInBar.count)
        let minValue = valuesInBar.min() ?? 0
        let maxValue = valuesInBar.max() ?? 0
        let maxDifference = maxValue - minValue
        
        // Normes de compression
        let normalRange: ClosedRange<Double>
        let maxAllowedDiff: Double
        
        switch engineType {
        case .essence:
            normalRange = 9.0...12.0
            maxAllowedDiff = 1.5
        case .diesel:
            normalRange = 18.0...22.0
            maxAllowedDiff = 2.0
        }
        
        // Déterminer le statut
        let status: CompressionStatus
        if average >= normalRange.lowerBound && average <= normalRange.upperBound {
            status = maxDifference <= maxAllowedDiff ? .normal : .low
        } else if average < normalRange.lowerBound * 0.8 {
            status = .critical
        } else {
            status = .low
        }
        
        // Alertes
        var alerts: [String] = []
        if average < normalRange.lowerBound {
            alerts.append("Compression moyenne en dessous de la normale")
        }
        if maxDifference > maxAllowedDiff {
            alerts.append("Écart trop important entre cylindres")
        }
        if average < normalRange.lowerBound * 0.7 {
            alerts.append("Compression critique - moteur nécessite révision urgente")
        }
        
        // Cylindres défaillants
        var failingCylinders: [Int] = []
        for (index, value) in valuesInBar.enumerated() {
            if value < normalRange.lowerBound * 0.8 || abs(value - average) > maxAllowedDiff {
                failingCylinders.append(index)
            }
        }
        
        return CompressionAnalysis(
            average: average,
            maxDifference: maxDifference,
            status: status,
            alerts: alerts,
            failingCylinders: failingCylinders,
            maxAllowedDifference: maxAllowedDiff
        )
    }
}

// MARK: - AI Service
class CompressionAIService {
    static let shared = CompressionAIService()
    private init() {}
    
    private func getAPIKey() -> String? {
        Bundle.main.object(forInfoDictionaryKey: "DEEPSEEK_API_KEY") as? String
    }
    
    func analyze(prompt: String) async -> String? {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            print("[CompressionAIService] ❌ Clé API manquante")
            return nil
        }
        
        guard let url = URL(string: "https://api.deepseek.com/v1/chat/completions") else {
            print("[CompressionAIService] ❌ URL invalide")
            return nil
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 20.0
        
        let payload: [String: Any] = [
            "model": "deepseek-chat",
            "messages": [
                ["role": "system", "content": "Tu es un expert en mécanique automobile. Réponds de manière claire et pédagogique."],
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.7,
            "max_tokens": 400
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // Vérifier le code de réponse HTTP
            if let httpResponse = response as? HTTPURLResponse {
                print("[CompressionAIService] Status code: \(httpResponse.statusCode)")
                if httpResponse.statusCode != 200 {
                    if let errorString = String(data: data, encoding: .utf8) {
                        print("[CompressionAIService] ❌ Erreur HTTP: \(errorString)")
                    }
                    return nil
                }
            }
            
            // Déboguer la réponse
            if let responseString = String(data: data, encoding: .utf8) {
                print("[CompressionAIService] ✅ Réponse reçue: \(responseString.prefix(200))...")
            }
            
            struct Response: Codable {
                let choices: [Choice]?
                struct Choice: Codable {
                    let message: Message
                }
                struct Message: Codable {
                    let content: String
                }
                let error: ErrorResponse?
            }
            
            struct ErrorResponse: Codable {
                let message: String?
                let type: String?
            }
            
            let decoder = JSONDecoder()
            let decoded = try decoder.decode(Response.self, from: data)
            
            // Vérifier s'il y a une erreur
            if let error = decoded.error {
                print("[CompressionAIService] ❌ Erreur API: \(error.message ?? "Inconnue")")
                return nil
            }
            
            guard let choices = decoded.choices, !choices.isEmpty,
                  let content = choices.first?.message.content else {
                print("[CompressionAIService] ❌ Aucune réponse dans les choix")
                return nil
            }
            
            let trimmedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
            print("[CompressionAIService] ✅ Analyse générée avec succès (\(trimmedContent.count) caractères)")
            return trimmedContent
            
        } catch {
            print("[CompressionAIService] ❌ Erreur: \(error.localizedDescription)")
            if let decodingError = error as? DecodingError {
                print("[CompressionAIService] Détails décodage: \(decodingError)")
            }
            return nil
        }
    }
}

