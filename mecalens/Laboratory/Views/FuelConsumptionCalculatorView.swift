//
//  FuelConsumptionCalculatorView.swift
//  mecaLens1
//
//  Calculateur de consommation de carburant avec analyse IA
//

import SwiftUI

struct FuelConsumptionCalculatorView: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    @State private var distance: Double = 100 // km
    @State private var fuelConsumed: Double = 8 // L
    @State private var fuelType: FuelType = .essence
    @State private var drivingStyle: DrivingStyle = .normal
    @State private var fuelPrice: Double = 1.80 // €/L
    @State private var showAIAnalysis = false
    @State private var aiAnalysis: String = ""
    @State private var isLoadingAI = false
    
    @StateObject private var calculator = FuelConsumptionCalculator()
    
    var analysis: FuelConsumptionAnalysis? {
        calculator.analyze(
            distance: distance,
            fuelConsumed: fuelConsumed,
            fuelType: fuelType,
            drivingStyle: drivingStyle,
            fuelPrice: fuelPrice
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
                            
                            // Comparison
                            comparisonSection(analysis)
                            
                            // AI Analysis
                            if showAIAnalysis {
                                aiAnalysisSection
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Consommation")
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
            Image(systemName: "fuelpump.fill")
                .font(.system(size: 50))
                .foregroundColor(.green)
            Text("Analysez votre consommation")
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
            // Distance
            VStack(alignment: .leading, spacing: 8) {
                Text("Distance parcourue (km)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textSecondary)
                TextField("100", value: $distance, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
            }
            
            // Carburant consommé
            VStack(alignment: .leading, spacing: 8) {
                Text("Carburant consommé (L)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textSecondary)
                TextField("8", value: $fuelConsumed, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
            }
            
            // Type de carburant
            VStack(alignment: .leading, spacing: 8) {
                Text("Type de carburant")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textSecondary)
                Picker("Carburant", selection: $fuelType) {
                    Text("Essence").tag(FuelType.essence)
                    Text("Diesel").tag(FuelType.diesel)
                    Text("E85").tag(FuelType.e85)
                    Text("Électrique").tag(FuelType.electric)
                }
                .pickerStyle(.menu)
            }
            
            // Style de conduite
            VStack(alignment: .leading, spacing: 8) {
                Text("Style de conduite")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textSecondary)
                Picker("Conduite", selection: $drivingStyle) {
                    Text("Calme").tag(DrivingStyle.calm)
                    Text("Normale").tag(DrivingStyle.normal)
                    Text("Sportive").tag(DrivingStyle.sporty)
                }
                .pickerStyle(.segmented)
            }
            
            // Prix du carburant
            VStack(alignment: .leading, spacing: 8) {
                Text("Prix du carburant (€/L)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textSecondary)
                TextField("1.80", value: $fuelPrice, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
            }
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    private func resultsSection(_ analysis: FuelConsumptionAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Résultats")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            // Consommation L/100km
            HStack {
                VStack(alignment: .leading) {
                    Text("Consommation")
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                    Text("\(analysis.consumptionPer100km, specifier: "%.2f") L/100 km")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(analysis.consumptionLevel.color)
                }
                Spacer()
                Text(analysis.consumptionLevel.description)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(analysis.consumptionLevel.color)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(analysis.consumptionLevel.color.opacity(0.15))
                    .cornerRadius(8)
            }
            .padding(16)
            .background(theme.surfaceColor)
            .cornerRadius(12)
            
            // Coût
            HStack {
                Text("Coût du trajet")
                    .font(.system(size: 14))
                    .foregroundColor(theme.textSecondary)
                Spacer()
                Text("\(analysis.tripCost, specifier: "%.2f") €")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
            }
            .padding(12)
            .background(theme.surfaceColor)
            .cornerRadius(8)
            
            // Estimation mensuelle
            HStack {
                Text("Estimation mensuelle (1000 km)")
                    .font(.system(size: 14))
                    .foregroundColor(theme.textSecondary)
                Spacer()
                Text("\(analysis.monthlyEstimate, specifier: "%.0f") €")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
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
    
    private func comparisonSection(_ analysis: FuelConsumptionAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Comparaison")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            // Conduite économique vs agressive
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Conduite économique")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.green)
                        Text("\(analysis.economicalConsumption, specifier: "%.2f") L/100 km")
                            .font(.system(size: 16))
                            .foregroundColor(theme.textSecondary)
                    }
                    Spacer()
                    Text("\(analysis.economicalCost, specifier: "%.2f") €")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.green)
                }
                .padding(12)
                .background(Color.green.opacity(0.1))
                .cornerRadius(8)
                
                HStack {
                    VStack(alignment: .leading) {
                        Text("Conduite actuelle")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        Text("\(analysis.consumptionPer100km, specifier: "%.2f") L/100 km")
                            .font(.system(size: 16))
                            .foregroundColor(theme.textSecondary)
                    }
                    Spacer()
                    Text("\(analysis.tripCost, specifier: "%.2f") €")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.textPrimary)
                }
                .padding(12)
                .background(theme.surfaceColor)
                .cornerRadius(8)
                
                HStack {
                    VStack(alignment: .leading) {
                        Text("Conduite sportive")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.red)
                        Text("\(analysis.sportyConsumption, specifier: "%.2f") L/100 km")
                            .font(.system(size: 16))
                            .foregroundColor(theme.textSecondary)
                    }
                    Spacer()
                    Text("\(analysis.sportyCost, specifier: "%.2f") €")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.red)
                }
                .padding(12)
                .background(Color.red.opacity(0.1))
                .cornerRadius(8)
            }
            
            // Économie potentielle
            if analysis.potentialSavings > 0 {
                HStack {
                    Image(systemName: "eurosign.circle.fill")
                        .foregroundColor(.green)
                    Text("Économie potentielle (conduite économique)")
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                    Spacer()
                    Text("\(analysis.potentialSavings, specifier: "%.2f") €")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.green)
                }
                .padding(16)
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
            }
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
    
    private func loadAIAnalysis(analysis: FuelConsumptionAnalysis) async {
        isLoadingAI = true
        showAIAnalysis = true
        
        let prompt = """
        Tu es un expert en mécanique automobile. Analyse cette consommation:
        
        Distance: \(String(format: "%.0f", distance)) km
        Carburant: \(String(format: "%.2f", fuelConsumed)) L
        Type: \(fuelType.rawValue)
        Style: \(drivingStyle.rawValue)
        Consommation: \(String(format: "%.2f", analysis.consumptionPer100km)) L/100 km
        Niveau: \(analysis.consumptionLevel.description)
        Coût trajet: \(String(format: "%.2f", analysis.tripCost)) €
        
        Explique:
        1. L'analyse du style de conduite
        2. Des conseils personnalisés pour réduire la consommation
        3. L'impact mécanique sur la consommation
        4. Des recommandations de maintenance
        
        Réponds en français, de manière claire (max 150 mots).
        """
        
        let result = await FuelConsumptionAIService.shared.analyze(prompt: prompt)
        if let analysis = result {
            aiAnalysis = analysis
        } else {
            aiAnalysis = "⚠️ Impossible de charger l'analyse IA. Vérifiez votre connexion internet et votre clé API DeepSeek dans les paramètres de l'application."
        }
        isLoadingAI = false
    }
}

// MARK: - Models
enum FuelType: String, CaseIterable {
    case essence = "Essence"
    case diesel = "Diesel"
    case e85 = "E85"
    case electric = "Électrique"
}

enum DrivingStyle: String, CaseIterable {
    case calm = "Calme"
    case normal = "Normale"
    case sporty = "Sportive"
}

struct FuelConsumptionAnalysis {
    let consumptionPer100km: Double
    let tripCost: Double
    let monthlyEstimate: Double
    let consumptionLevel: ConsumptionLevel
    let economicalConsumption: Double
    let economicalCost: Double
    let sportyConsumption: Double
    let sportyCost: Double
    let potentialSavings: Double
}

enum ConsumptionLevel {
    case excellent
    case good
    case average
    case high
    case veryHigh
    
    var color: Color {
        switch self {
        case .excellent: return .green
        case .good: return .blue
        case .average: return .orange
        case .high: return .red
        case .veryHigh: return .purple
        }
    }
    
    var description: String {
        switch self {
        case .excellent: return "Excellent"
        case .good: return "Bon"
        case .average: return "Moyen"
        case .high: return "Élevé"
        case .veryHigh: return "Très élevé"
        }
    }
}

// MARK: - Calculator
class FuelConsumptionCalculator: ObservableObject {
    func analyze(distance: Double, fuelConsumed: Double, fuelType: FuelType, drivingStyle: DrivingStyle, fuelPrice: Double) -> FuelConsumptionAnalysis? {
        guard distance > 0, fuelConsumed > 0 else { return nil }
        
        // Consommation L/100 km
        let consumptionPer100km = (fuelConsumed / distance) * 100
        
        // Coût du trajet
        let tripCost = fuelConsumed * fuelPrice
        
        // Estimation mensuelle (1000 km)
        let monthlyConsumption = consumptionPer100km * 10
        let monthlyEstimate = monthlyConsumption * fuelPrice
        
        // Niveau de consommation (selon type de carburant)
        let consumptionLevel: ConsumptionLevel
        switch fuelType {
        case .essence:
            if consumptionPer100km < 6 {
                consumptionLevel = .excellent
            } else if consumptionPer100km < 8 {
                consumptionLevel = .good
            } else if consumptionPer100km < 10 {
                consumptionLevel = .average
            } else if consumptionPer100km < 12 {
                consumptionLevel = .high
            } else {
                consumptionLevel = .veryHigh
            }
        case .diesel:
            if consumptionPer100km < 5 {
                consumptionLevel = .excellent
            } else if consumptionPer100km < 7 {
                consumptionLevel = .good
            } else if consumptionPer100km < 9 {
                consumptionLevel = .average
            } else if consumptionPer100km < 11 {
                consumptionLevel = .high
            } else {
                consumptionLevel = .veryHigh
            }
        case .e85:
            if consumptionPer100km < 8 {
                consumptionLevel = .excellent
            } else if consumptionPer100km < 10 {
                consumptionLevel = .good
            } else if consumptionPer100km < 12 {
                consumptionLevel = .average
            } else if consumptionPer100km < 14 {
                consumptionLevel = .high
            } else {
                consumptionLevel = .veryHigh
            }
        case .electric:
            // Pour l'électrique, on convertit en kWh/100km (approximatif)
            consumptionLevel = .excellent // L'électrique est toujours excellent
        }
        
        // Consommation selon style de conduite
        let economicalConsumption = consumptionPer100km * 0.85 // -15%
        let sportyConsumption = consumptionPer100km * 1.25 // +25%
        
        let economicalCost = (economicalConsumption / 100) * distance * fuelPrice
        let sportyCost = (sportyConsumption / 100) * distance * fuelPrice
        
        let potentialSavings = tripCost - economicalCost
        
        return FuelConsumptionAnalysis(
            consumptionPer100km: consumptionPer100km,
            tripCost: tripCost,
            monthlyEstimate: monthlyEstimate,
            consumptionLevel: consumptionLevel,
            economicalConsumption: economicalConsumption,
            economicalCost: economicalCost,
            sportyConsumption: sportyConsumption,
            sportyCost: sportyCost,
            potentialSavings: max(0, potentialSavings)
        )
    }
}

// MARK: - AI Service
class FuelConsumptionAIService {
    static let shared = FuelConsumptionAIService()
    private init() {}
    
    private func getAPIKey() -> String? {
        Bundle.main.object(forInfoDictionaryKey: "DEEPSEEK_API_KEY") as? String
    }
    
    func analyze(prompt: String) async -> String? {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            print("[FuelConsumptionAIService] ❌ Clé API manquante")
            return nil
        }
        
        guard let url = URL(string: "https://api.deepseek.com/v1/chat/completions") else {
            print("[FuelConsumptionAIService] ❌ URL invalide")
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
                print("[FuelConsumptionAIService] Status code: \(httpResponse.statusCode)")
                if httpResponse.statusCode != 200 {
                    if let errorString = String(data: data, encoding: .utf8) {
                        print("[FuelConsumptionAIService] ❌ Erreur HTTP: \(errorString)")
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
                print("[FuelConsumptionAIService] ❌ Erreur API: \(error.message ?? "Inconnue")")
                return nil
            }
            
            guard let choices = decoded.choices, !choices.isEmpty,
                  let content = choices.first?.message.content else {
                print("[FuelConsumptionAIService] ❌ Aucune réponse dans les choix")
                return nil
            }
            
            let trimmedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
            print("[FuelConsumptionAIService] ✅ Analyse générée avec succès")
            return trimmedContent
            
        } catch {
            print("[FuelConsumptionAIService] ❌ Erreur: \(error.localizedDescription)")
            if let decodingError = error as? DecodingError {
                print("[FuelConsumptionAIService] Détails décodage: \(decodingError)")
            }
            return nil
        }
    }
}

