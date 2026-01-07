// File: FaultSimulatorView.swift
//
//  FaultSimulatorView.swift
//  mecaLens1
//
//  Vue principale du simulateur d'avarie

import SwiftUI

struct FaultSimulatorView: View {
    @StateObject private var viewModel = FaultSimulatorViewModel()
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedSymptom: Symptom?
    @State private var showContextForm = false
    @State private var showDiagnosis: FaultDiagnosis?
    @State private var showHistory = false
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerView
                    
                    // Symptom Selection
                    symptomSelectionView
                    
                    // Quick Scenarios
                    quickScenariosView
                    
                    // Recent Diagnoses
                    if !viewModel.diagnoses.isEmpty {
                        recentDiagnosesView
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
        .sheet(isPresented: $showContextForm) {
            if let symptom = selectedSymptom {
                FaultContextView(symptom: symptom, viewModel: viewModel) { diagnosis in
                    showDiagnosis = diagnosis
                }
                .environmentObject(theme)
                .environmentObject(languageManager)
            }
        }
        .sheet(item: $showDiagnosis) { diagnosis in
            DiagnosisDetailView(diagnosis: diagnosis, viewModel: viewModel)
                .environmentObject(theme)
                .environmentObject(languageManager)
        }
        .sheet(isPresented: $showHistory) {
            FaultHistoryView(viewModel: viewModel)
                .environmentObject(theme)
                .environmentObject(languageManager)
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(theme.primaryColor)
                    .padding(.trailing, 4)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Simulateur d'avarie")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                Text("Diagnostic intelligent des pannes")
                    .font(.system(size: 16))
                    .foregroundColor(theme.textSecondary)
            }
            
            Spacer()
            
            Button {
                showHistory = true
            } label: {
                Image(systemName: "clock.fill")
                    .font(.system(size: 24))
                    .foregroundColor(theme.primaryColor)
            }
        }
        .padding(.top, 20)
    }
    
    // MARK: - Symptom Selection
    private var symptomSelectionView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Sélectionnez un symptôme")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(Symptom.allCases, id: \.self) { symptom in
                    SymptomCard(symptom: symptom) {
                        selectedSymptom = symptom
                        showContextForm = true
                    }
                    .environmentObject(theme)
                }
            }
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(20)
    }
    
    // MARK: - Quick Scenarios
    private var quickScenariosView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Scénarios prédéfinis")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    QuickScenarioCard(
                        title: "Sifflement turbo",
                        symptom: .noise,
                        viewModel: viewModel
                    ) { diagnosis in
                        showDiagnosis = diagnosis
                    }
                    .environmentObject(theme)
                    
                    QuickScenarioCard(
                        title: "Fumée bleue",
                        symptom: .smoke,
                        viewModel: viewModel
                    ) { diagnosis in
                        showDiagnosis = diagnosis
                    }
                    .environmentObject(theme)
                    
                    QuickScenarioCard(
                        title: "Surchauffe",
                        symptom: .overheating,
                        viewModel: viewModel
                    ) { diagnosis in
                        showDiagnosis = diagnosis
                    }
                    .environmentObject(theme)
                }
            }
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(20)
    }
    
    // MARK: - Recent Diagnoses
    private var recentDiagnosesView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Diagnostics récents")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            ForEach(viewModel.diagnoses.prefix(3)) { diagnosis in
                DiagnosisCard(diagnosis: diagnosis) {
                    showDiagnosis = diagnosis
                }
                .environmentObject(theme)
            }
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(20)
    }
}

// MARK: - Symptom Card
struct SymptomCard: View {
    @EnvironmentObject var theme: ThemeManager
    let symptom: Symptom
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: symptom.icon)
                    .font(.system(size: 32))
                    .foregroundColor(theme.primaryColor)
                
                Text(symptom.rawValue)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(theme.surfaceColor)
            .cornerRadius(16)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Quick Scenario Card
struct QuickScenarioCard: View {
    @EnvironmentObject var theme: ThemeManager
    let title: String
    let symptom: Symptom
    @ObservedObject var viewModel: FaultSimulatorViewModel
    var onResult: (FaultDiagnosis) -> Void = { _ in }
    
    var body: some View {
        Button {
            Task {
                let context = FaultContext(symptom: symptom)
                await viewModel.analyzeFault(context: context)
                if let latest = viewModel.diagnoses.first {
                    onResult(latest)
                }
            }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: symptom.icon)
                    .font(.system(size: 24))
                    .foregroundColor(theme.primaryColor)
                
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
            }
            .padding(16)
            .frame(width: 140)
            .background(theme.surfaceColor)
            .cornerRadius(16)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Diagnosis Card
struct DiagnosisCard: View {
    @EnvironmentObject var theme: ThemeManager
    let diagnosis: FaultDiagnosis
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(diagnosis.context.symptom.rawValue)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Text(diagnosis.createdAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.system(size: 12))
                        .foregroundColor(theme.textSecondary)
                    
                    if let topCause = diagnosis.possibleCauses.first {
                        Text("\(Int(topCause.probability * 100))% - \(topCause.title)")
                            .font(.system(size: 12))
                            .foregroundColor(theme.primaryColor)
                            .lineLimit(1)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(theme.textSecondary)
            }
            .padding(16)
            .background(theme.surfaceColor)
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}

