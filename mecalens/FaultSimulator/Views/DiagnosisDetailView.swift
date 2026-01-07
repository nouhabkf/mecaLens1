// File: DiagnosisDetailView.swift
//
//  DiagnosisDetailView.swift
//  mecaLens1
//
//  Vue de détail d'un diagnostic

import SwiftUI

struct DiagnosisDetailView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @State var diagnosis: FaultDiagnosis
    @ObservedObject var viewModel: FaultSimulatorViewModel
    
    @State private var selectedCause: PossibleCause?
    @State private var showFeedback = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Context Summary
                    contextSummary
                    
                    // Possible Causes
                    possibleCausesSection
                }
                .padding(20)
            }
            .background(theme.backgroundColor)
            .navigationTitle("Diagnostic")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.backward")
                            .foregroundColor(theme.primaryColor)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                    .foregroundColor(theme.primaryColor)
                }
            }
            .sheet(item: $selectedCause) { cause in
                CauseDetailView(cause: cause, diagnosis: $diagnosis, viewModel: viewModel)
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
            .sheet(isPresented: $showFeedback) {
                FeedbackView(diagnosis: $diagnosis, viewModel: viewModel)
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
        }
    }
    
    // MARK: - Context Summary
    private var contextSummary: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Contexte")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            HStack {
                Image(systemName: diagnosis.context.symptom.icon)
                Text(diagnosis.context.symptom.rawValue)
            }
            .font(.system(size: 16))
            .foregroundColor(theme.textSecondary)
            
            if let speed = diagnosis.context.speed {
                Label("\(speed) km/h", systemImage: "speedometer")
                    .font(.system(size: 14))
                    .foregroundColor(theme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    // MARK: - Possible Causes
    private var possibleCausesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Causes probables")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            ForEach(diagnosis.possibleCauses) { cause in
                CauseCard(cause: cause) {
                    selectedCause = cause
                }
                .environmentObject(theme)
            }
            
            // Feedback Button
            Button {
                showFeedback = true
            } label: {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Marquer la résolution")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(theme.primaryColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(theme.primaryColor.opacity(0.1))
                .cornerRadius(12)
            }
        }
    }
}

// MARK: - Cause Card
struct CauseCard: View {
    @EnvironmentObject var theme: ThemeManager
    let cause: PossibleCause
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    // Probability Badge
                    Text("\(Int(cause.probability * 100))%")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(cause.urgency.color)
                        .cornerRadius(8)
                    
                    Spacer()
                    
                    // Urgency Badge
                    Text(cause.urgency.rawValue)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(cause.urgency.color)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(cause.urgency.color.opacity(0.2))
                        .cornerRadius(6)
                }
                
                Text(cause.title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                Text(cause.description)
                    .font(.system(size: 14))
                    .foregroundColor(theme.textSecondary)
                    .lineLimit(3)
                
                // Animation Preview
                if cause.animationType != .none {
                    MiniAnimationView(type: cause.animationType)
                        .frame(height: 80)
                        .frame(maxWidth: .infinity)
                        .background(theme.surfaceColor)
                        .cornerRadius(12)
                }
            }
            .padding(16)
            .background(theme.cardColor)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(theme.borderColor, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Cause Detail View
struct CauseDetailView: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    let cause: PossibleCause
    @Binding var diagnosis: FaultDiagnosis
    @ObservedObject var viewModel: FaultSimulatorViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Animation
                    if cause.animationType != .none {
                        MiniAnimationView(type: cause.animationType)
                            .frame(height: 200)
                            .frame(maxWidth: .infinity)
                            .background(theme.cardColor)
                            .cornerRadius(20)
                    }
                    
                    // Description
                    Text(cause.description)
                        .font(.system(size: 15))
                        .foregroundColor(theme.textSecondary)
                        .padding(16)
                        .background(theme.cardColor)
                        .cornerRadius(16)
                    
                    // Diagnostic Steps
                    diagnosticStepsSection
                    
                    // Actions
                    actionsSection
                }
                .padding(20)
            }
            .background(theme.backgroundColor)
            .navigationTitle(cause.title)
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
    
    private var diagnosticStepsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Étapes de diagnostic")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            ForEach(cause.diagnosticSteps) { step in
                HStack(alignment: .top, spacing: 12) {
                    Circle()
                        .fill(theme.primaryColor)
                        .frame(width: 24, height: 24)
                        .overlay(
                            Text("\(cause.diagnosticSteps.firstIndex(where: { $0.id == step.id }) ?? 0 + 1)")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(step.title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        
                        Text(step.description)
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                    }
                }
            }
        }
        .padding(16)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    private var actionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !cause.shortTermActions.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Actions court terme")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    ForEach(cause.shortTermActions, id: \.self) { action in
                        HStack(alignment: .top) {
                            Image(systemName: "arrow.right.circle.fill")
                                .foregroundColor(theme.primaryColor)
                            Text(action)
                                .font(.system(size: 14))
                                .foregroundColor(theme.textSecondary)
                        }
                    }
                }
            }
            
            if !cause.longTermActions.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Actions long terme")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    ForEach(cause.longTermActions, id: \.self) { action in
                        HStack(alignment: .top) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text(action)
                                .font(.system(size: 14))
                                .foregroundColor(theme.textSecondary)
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
}

// MARK: - Feedback View
struct FeedbackView: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    @Binding var diagnosis: FaultDiagnosis
    @ObservedObject var viewModel: FaultSimulatorViewModel
    
    @State private var resolutionStatus: FaultDiagnosis.ResolutionStatus?
    @State private var feedback = ""
    @State private var photos: [UIImage] = []
    @State private var showImagePicker = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    Text("Résolution")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Picker("Statut", selection: $resolutionStatus) {
                        Text("Résolu").tag(FaultDiagnosis.ResolutionStatus.resolved as FaultDiagnosis.ResolutionStatus?)
                        Text("Non résolu").tag(FaultDiagnosis.ResolutionStatus.notResolved as FaultDiagnosis.ResolutionStatus?)
                        Text("Envoyé au garage").tag(FaultDiagnosis.ResolutionStatus.sentToGarage as FaultDiagnosis.ResolutionStatus?)
                    }
                    .pickerStyle(.segmented)
                    
                    TextEditor(text: $feedback)
                        .frame(minHeight: 100)
                        .padding(12)
                        .background(theme.surfaceColor)
                        .cornerRadius(12)
                    
                    Button {
                        saveFeedback()
                    } label: {
                        Text("Enregistrer")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(theme.accentGradient)
                            .cornerRadius(12)
                    }
                    .disabled(resolutionStatus == nil)
                }
                .padding(20)
            }
            .navigationTitle("Feedback")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.backward")
                            .foregroundColor(theme.primaryColor)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func saveFeedback() {
        diagnosis.resolutionStatus = resolutionStatus
        diagnosis.resolvedAt = resolutionStatus == .resolved ? Date() : nil
        diagnosis.feedback = feedback.isEmpty ? nil : feedback
        diagnosis.feedbackPhotos = photos.compactMap { $0.jpegData(compressionQuality: 0.8) }
        
        viewModel.updateDiagnosis(diagnosis)
        dismiss()
    }
}

// MARK: - Fault History View
struct FaultHistoryView: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    @ObservedObject var viewModel: FaultSimulatorViewModel
    
    var body: some View {
        NavigationView {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                if viewModel.diagnoses.isEmpty {
                    VStack {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 60))
                            .foregroundColor(theme.textSecondary.opacity(0.5))
                        Text("Aucun historique")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.diagnoses) { diagnosis in
                                DiagnosisCard(diagnosis: diagnosis) {}
                                    .environmentObject(theme)
                            }
                        }
                        .padding(20)
                    }
                }
            }
            .navigationTitle("Historique")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.backward")
                            .foregroundColor(theme.primaryColor)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                }
            }
        }
    }
}

