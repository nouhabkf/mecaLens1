//
//  PerformanceAnalyzerView.swift
//  mecaLens1
//
//  Analyseur de performance moteur avec graphiques et IA
//

import SwiftUI

struct PerformanceAnalyzerView: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    @State private var power: Double = 150 // ch
    @State private var torque: Double = 300 // Nm
    @State private var weight: Double = 1500 // kg
    @State private var transmissionType: TransmissionType = .manual
    @State private var showAIAnalysis = false
    @State private var aiAnalysis: String = ""
    @State private var isLoadingAI = false
    
    @StateObject private var analyzer = PerformanceAnalyzer()
    
    var analysis: PerformanceAnalysis? {
        analyzer.analyze(
            power: power,
            torque: torque,
            weight: weight,
            transmissionType: transmissionType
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
                        
                        // Inputs
                        inputsSection
                        
                        // Results
                        if let analysis = analysis {
                            resultsSection(analysis)
                            
                            // Graphiques
                            chartsSection(analysis)
                            
                            // AI Analysis
                            if showAIAnalysis {
                                aiAnalysisSection
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Performance Moteur")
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
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 50))
                .foregroundColor(.blue)
            Text("Analysez les performances théoriques")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(theme.textPrimary)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    private var inputsSection: some View {
        VStack(spacing: 16) {
            // Puissance
            VStack(alignment: .leading, spacing: 8) {
                Text("Puissance (ch)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textSecondary)
                TextField("150", value: $power, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
            }
            
            // Couple
            VStack(alignment: .leading, spacing: 8) {
                Text("Couple (Nm)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textSecondary)
                TextField("300", value: $torque, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
            }
            
            // Poids
            VStack(alignment: .leading, spacing: 8) {
                Text("Poids du véhicule (kg)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textSecondary)
                TextField("1500", value: $weight, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
            }
            
            // Transmission
            VStack(alignment: .leading, spacing: 8) {
                Text("Type de transmission")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textSecondary)
                Picker("Transmission", selection: $transmissionType) {
                    Text("Manuelle").tag(TransmissionType.manual)
                    Text("Automatique").tag(TransmissionType.automatic)
                    Text("CVT").tag(TransmissionType.cvt)
                }
                .pickerStyle(.menu)
            }
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    private func resultsSection(_ analysis: PerformanceAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Résultats")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            // Rapport poids/puissance
            HStack {
                VStack(alignment: .leading) {
                    Text("Rapport poids/puissance")
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                    Text("\(analysis.weightToPowerRatio, specifier: "%.1f") kg/ch")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(analysis.performanceLevel.color)
                }
                Spacer()
                Text(analysis.performanceLevel.description)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(analysis.performanceLevel.color)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(analysis.performanceLevel.color.opacity(0.15))
                    .cornerRadius(8)
            }
            .padding(16)
            .background(theme.surfaceColor)
            .cornerRadius(12)
            
            // Accélération 0-100
            HStack {
                Text("Accélération 0-100 km/h")
                    .font(.system(size: 14))
                    .foregroundColor(theme.textSecondary)
                Spacer()
                Text("\(analysis.acceleration0100, specifier: "%.1f") s")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
            }
            .padding(12)
            .background(theme.surfaceColor)
            .cornerRadius(8)
            
            // Comportement
            HStack {
                Text("Comportement moteur")
                    .font(.system(size: 14))
                    .foregroundColor(theme.textSecondary)
                Spacer()
                Text(analysis.behavior.description)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(analysis.behavior.color)
            }
            .padding(12)
            .background(theme.surfaceColor)
            .cornerRadius(8)
            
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
    
    private func chartsSection(_ analysis: PerformanceAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Courbes de performance")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            // Graphique puissance
            VStack(alignment: .leading, spacing: 8) {
                Text("Puissance vs Régime")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                
                SimpleLineChart(
                    data: analysis.powerCurve.map { ($0.rpm, $0.power) },
                    color: .blue,
                    yLabel: "ch",
                    maxY: analysis.powerCurve.map { $0.power }.max() ?? 200
                )
                .frame(height: 150)
            }
            .padding(16)
            .background(theme.surfaceColor)
            .cornerRadius(12)
            
            // Graphique couple
            VStack(alignment: .leading, spacing: 8) {
                Text("Couple vs Régime")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                
                SimpleLineChart(
                    data: analysis.torqueCurve.map { ($0.rpm, $0.torque) },
                    color: .orange,
                    yLabel: "Nm",
                    maxY: analysis.torqueCurve.map { $0.torque }.max() ?? 400
                )
                .frame(height: 150)
            }
            .padding(16)
            .background(theme.surfaceColor)
            .cornerRadius(12)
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
    
    private func loadAIAnalysis(analysis: PerformanceAnalysis) async {
        isLoadingAI = true
        showAIAnalysis = true
        
        let prompt = """
        Tu es un expert en mécanique automobile. Analyse ces performances:
        
        Puissance: \(String(format: "%.0f", power)) ch
        Couple: \(String(format: "%.0f", torque)) Nm
        Poids: \(String(format: "%.0f", weight)) kg
        Transmission: \(transmissionType.rawValue)
        Rapport poids/puissance: \(String(format: "%.1f", analysis.weightToPowerRatio)) kg/ch
        Accélération 0-100: \(String(format: "%.1f", analysis.acceleration0100)) s
        Niveau: \(analysis.performanceLevel.description)
        Comportement: \(analysis.behavior.description)
        
        Explique:
        1. L'interprétation de ces performances
        2. Comparaison avec des véhicules similaires
        3. Comment améliorer théoriquement les performances
        4. Points forts et faiblesses de cette configuration
        
        Réponds en français, de manière claire (max 150 mots).
        """
        
        let result = await PerformanceAIService.shared.analyze(prompt: prompt)
        if let analysis = result {
            aiAnalysis = analysis
        } else {
            aiAnalysis = "⚠️ Impossible de charger l'analyse IA. Vérifiez votre connexion internet et votre clé API DeepSeek dans les paramètres de l'application."
        }
        isLoadingAI = false
    }
}

// MARK: - Models
enum TransmissionType: String, CaseIterable {
    case manual = "Manuelle"
    case automatic = "Automatique"
    case cvt = "CVT"
}

struct PerformanceAnalysis {
    let weightToPowerRatio: Double
    let acceleration0100: Double
    let performanceLevel: PerformanceLevel
    let behavior: EngineBehavior
    let powerCurve: [PowerPoint]
    let torqueCurve: [TorquePoint]
}

enum PerformanceLevel {
    case excellent
    case good
    case average
    case poor
    
    var color: Color {
        switch self {
        case .excellent: return .green
        case .good: return .blue
        case .average: return .orange
        case .poor: return .red
        }
    }
    
    var description: String {
        switch self {
        case .excellent: return "Excellent"
        case .good: return "Bon"
        case .average: return "Moyen"
        case .poor: return "Faible"
        }
    }
}

enum EngineBehavior {
    case sporty
    case balanced
    case smooth
    
    var color: Color {
        switch self {
        case .sporty: return .red
        case .balanced: return .blue
        case .smooth: return .green
        }
    }
    
    var description: String {
        switch self {
        case .sporty: return "Sportif"
        case .balanced: return "Équilibré"
        case .smooth: return "Souple"
        }
    }
}

struct PowerPoint {
    let rpm: Int
    let power: Double
}

struct TorquePoint {
    let rpm: Int
    let torque: Double
}

// MARK: - Analyzer
class PerformanceAnalyzer: ObservableObject {
    func analyze(power: Double, torque: Double, weight: Double, transmissionType: TransmissionType) -> PerformanceAnalysis {
        // Rapport poids/puissance (kg/ch)
        let weightToPowerRatio = weight / power
        
        // Estimation accélération 0-100 km/h (formule simplifiée)
        // Facteur de transmission
        let transmissionFactor: Double
        switch transmissionType {
        case .manual: transmissionFactor = 1.0
        case .automatic: transmissionFactor = 0.95
        case .cvt: transmissionFactor = 0.90
        }
        
        // Formule approximative: t = k * (P/m)^(-0.5) où k dépend de la transmission
        let baseAcceleration = 6.0 + (weightToPowerRatio - 5.0) * 0.3
        let acceleration0100 = baseAcceleration / transmissionFactor
        
        // Niveau de performance
        let performanceLevel: PerformanceLevel
        if weightToPowerRatio < 6 {
            performanceLevel = .excellent
        } else if weightToPowerRatio < 8 {
            performanceLevel = .good
        } else if weightToPowerRatio < 12 {
            performanceLevel = .average
        } else {
            performanceLevel = .poor
        }
        
        // Comportement moteur
        let behavior: EngineBehavior
        let powerToTorqueRatio = power / (torque / 1.36) // Conversion Nm en ch approximative
        if powerToTorqueRatio > 0.7 {
            behavior = .sporty
        } else if powerToTorqueRatio > 0.5 {
            behavior = .balanced
        } else {
            behavior = .smooth
        }
        
        // Courbes de performance (simulation)
        let powerCurve = generatePowerCurve(maxPower: power)
        let torqueCurve = generateTorqueCurve(maxTorque: torque)
        
        return PerformanceAnalysis(
            weightToPowerRatio: weightToPowerRatio,
            acceleration0100: max(acceleration0100, 3.0), // Minimum réaliste
            performanceLevel: performanceLevel,
            behavior: behavior,
            powerCurve: powerCurve,
            torqueCurve: torqueCurve
        )
    }
    
    private func generatePowerCurve(maxPower: Double) -> [PowerPoint] {
        var points: [PowerPoint] = []
        for rpm in stride(from: 1000, through: 6000, by: 500) {
            // Courbe de puissance typique (montée progressive, pic vers 5000-5500 rpm)
            let factor: Double
            if rpm < 3000 {
                factor = Double(rpm - 1000) / 2000.0 * 0.5
            } else if rpm < 5500 {
                factor = 0.5 + Double(rpm - 3000) / 2500.0 * 0.5
            } else {
                factor = 1.0 - Double(rpm - 5500) / 500.0 * 0.1
            }
            points.append(PowerPoint(rpm: rpm, power: maxPower * factor))
        }
        return points
    }
    
    private func generateTorqueCurve(maxTorque: Double) -> [TorquePoint] {
        var points: [TorquePoint] = []
        for rpm in stride(from: 1000, through: 6000, by: 500) {
            // Courbe de couple typique (plateau vers 2000-4000 rpm, puis descente)
            let factor: Double
            if rpm < 2000 {
                factor = Double(rpm - 1000) / 1000.0 * 0.8
            } else if rpm < 4000 {
                factor = 0.8 + Double(rpm - 2000) / 2000.0 * 0.2
            } else {
                factor = 1.0 - Double(rpm - 4000) / 2000.0 * 0.3
            }
            points.append(TorquePoint(rpm: rpm, torque: maxTorque * factor))
        }
        return points
    }
}

// MARK: - AI Service
class PerformanceAIService {
    static let shared = PerformanceAIService()
    private init() {}
    
    private func getAPIKey() -> String? {
        Bundle.main.object(forInfoDictionaryKey: "DEEPSEEK_API_KEY") as? String
    }
    
    func analyze(prompt: String) async -> String? {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            print("[PerformanceAIService] ❌ Clé API manquante")
            return nil
        }
        
        guard let url = URL(string: "https://api.deepseek.com/v1/chat/completions") else {
            print("[PerformanceAIService] ❌ URL invalide")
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
                print("[PerformanceAIService] Status code: \(httpResponse.statusCode)")
                if httpResponse.statusCode != 200 {
                    if let errorString = String(data: data, encoding: .utf8) {
                        print("[PerformanceAIService] ❌ Erreur HTTP: \(errorString)")
                    }
                    return nil
                }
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
                print("[PerformanceAIService] ❌ Erreur API: \(error.message ?? "Inconnue")")
                return nil
            }
            
            guard let choices = decoded.choices, !choices.isEmpty,
                  let content = choices.first?.message.content else {
                print("[PerformanceAIService] ❌ Aucune réponse dans les choix")
                return nil
            }
            
            let trimmedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
            print("[PerformanceAIService] ✅ Analyse générée avec succès")
            return trimmedContent
            
        } catch {
            print("[PerformanceAIService] ❌ Erreur: \(error.localizedDescription)")
            if let decodingError = error as? DecodingError {
                print("[PerformanceAIService] Détails décodage: \(decodingError)")
            }
            return nil
        }
    }
}

// MARK: - Simple Line Chart
struct SimpleLineChart: View {
    let data: [(Int, Double)]
    let color: Color
    let yLabel: String
    let maxY: Double
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Axes
                Path { path in
                    path.move(to: CGPoint(x: 30, y: geometry.size.height - 20))
                    path.addLine(to: CGPoint(x: geometry.size.width - 10, y: geometry.size.height - 20))
                    path.move(to: CGPoint(x: 30, y: 20))
                    path.addLine(to: CGPoint(x: 30, y: geometry.size.height - 20))
                }
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                
                // Line
                if !data.isEmpty {
                    Path { path in
                        let width = geometry.size.width - 40
                        let height = geometry.size.height - 40
                        let minX = data.map { Double($0.0) }.min() ?? 0
                        let maxX = data.map { Double($0.0) }.max() ?? 6000
                        
                        for (index, point) in data.enumerated() {
                            let x = 30 + (Double(point.0) - minX) / (maxX - minX) * width
                            let y = geometry.size.height - 20 - (point.1 / maxY) * height
                            
                            if index == 0 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                    .stroke(color, lineWidth: 2)
                    
                    // Points
                    ForEach(Array(data.enumerated()), id: \.offset) { index, point in
                        let width = geometry.size.width - 40
                        let height = geometry.size.height - 40
                        let minX = data.map { Double($0.0) }.min() ?? 0
                        let maxX = data.map { Double($0.0) }.max() ?? 6000
                        let x = 30 + (Double(point.0) - minX) / (maxX - minX) * width
                        let y = geometry.size.height - 20 - (point.1 / maxY) * height
                        
                        Circle()
                            .fill(color)
                            .frame(width: 6, height: 6)
                            .position(x: x, y: y)
                    }
                }
            }
        }
    }
}

