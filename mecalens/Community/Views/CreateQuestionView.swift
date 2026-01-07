//
//  CreateQuestionView.swift
//  mecaLens1
//
//  Vue de création guidée de question (formulaire structuré)
//

import SwiftUI

struct CreateQuestionView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    let partId: String?
    let partName: String?
    
    @StateObject private var discussionService = DiscussionService.shared
    @StateObject private var userManager = UserManager.shared
    
    @State private var title = ""
    @State private var content = ""
    @State private var selectedCategory: DiscussionCategory = .question
    @State private var selectedSymptom: SymptomType?
    @State private var temperatureCondition: DiscussionConditions.TemperatureCondition?
    @State private var vehicleState: DiscussionConditions.VehicleState?
    @State private var speed = ""
    @State private var selectedPhotos: [UIImage] = []
    @State private var showImagePicker = false
    @State private var showAIReformulate = false
    @State private var reformulatedTitle: String?
    @State private var showSimilarDiscussions = false
    @State private var similarDiscussions: [Discussion] = []
    
    var canSubmit: Bool {
        !title.isEmpty && title.count >= 10 && !content.isEmpty && content.count >= 20
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.surfaceColor
                    .ignoresSafeArea()
                
                mainContent
            }
            .navigationTitle("Nouvelle discussion")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                                .imageScale(.medium)
                            Text("Retour")
                                .font(.system(size: 17))
                        }
                        .foregroundColor(theme.primaryColor)
                    }
                }
            }
            .sheet(isPresented: $showImagePicker) {
                AddContentImagePicker(selectedImage: Binding(
                    get: { selectedPhotos.first },
                    set: { if let img = $0 { selectedPhotos.append(img) } }
                ))
            }
            .alert("Question reformulée par IA", isPresented: $showAIReformulate) {
                Button("Utiliser") {
                    if let reformulated = reformulatedTitle {
                        title = reformulated
                        reformulatedTitle = nil
                    }
                }
                Button("Annuler", role: .cancel) {
                    reformulatedTitle = nil
                }
            } message: {
                if let reformulated = reformulatedTitle {
                    Text(reformulated)
                }
            }
            .onChange(of: title) { oldValue, newValue in
                if newValue.count >= 10 {
                    Task {
                        similarDiscussions = await discussionService.suggestSimilarDiscussions(newValue)
                    }
                }
            }
        }
    }
    
    private var mainContent: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 24) {
                headerSection
                categorySelectionSection
                    .padding(.horizontal, 20)
                questionTitleSection
                    .padding(.horizontal, 20)
                if selectedCategory == .question {
                    symptomTypeSection
                        .padding(.horizontal, 20)
                }
                if selectedSymptom != nil {
                    conditionsSection
                        .padding(.horizontal, 20)
                }
                descriptionSection
                    .padding(.horizontal, 20)
                photosSection
                    .padding(.horizontal, 20)
                if !similarDiscussions.isEmpty {
                    similarDiscussionsAlert
                        .padding(.horizontal, 20)
                }
                submitButton
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
            }
            .padding(.top, 10)
        }
    }
    
    // MARK: - Category Selection
    private var categorySelectionSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Type de discussion")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(DiscussionCategory.allCases, id: \.self) { category in
                        categoryButton(category: category)
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(theme.cardColor)
                .shadow(color: theme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
    
    private func categoryButton(category: DiscussionCategory) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedCategory = category
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.system(size: 16, weight: .medium))
                    .imageScale(.medium)
                Text(category.rawValue)
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(selectedCategory == category ? .white : theme.textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(selectedCategory == category ? theme.primaryColor : theme.surfaceColor)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(selectedCategory == category ? Color.clear : theme.borderColor, lineWidth: 1.5)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Header Section
    @ViewBuilder
    private var headerSection: some View {
        if let partName = partName {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(theme.primaryColor.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "questionmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(theme.primaryColor)
                        .imageScale(.large)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Nouvelle question")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "car.fill")
                            .font(.system(size: 12))
                            .imageScale(.small)
                        Text(partName)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(theme.textSecondary)
                    }
                }
                
                Spacer()
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(theme.cardColor)
                    .shadow(color: theme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
            )
            .padding(.horizontal, 20)
            .padding(.top, 10)
        }
    }
    
    // MARK: - Question Title Section
    private var questionTitleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Votre question")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                Spacer()
                
                if !title.isEmpty && title.count >= 10 {
                    Button {
                        Task {
                            if let reformulated = await discussionService.reformulateQuestion(title, partName: partName) {
                                reformulatedTitle = reformulated
                                showAIReformulate = true
                            }
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 12, weight: .semibold))
                                .imageScale(.small)
                            Text("IA")
                                .font(.system(size: 12, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(
                            LinearGradient(
                                colors: [theme.primaryColor, theme.accentColor],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(10)
                        .shadow(color: theme.primaryColor.opacity(0.3), radius: 4, x: 0, y: 2)
                    }
                }
            }
            
            ZStack(alignment: .topLeading) {
                if title.isEmpty {
                    Text("Ex: Pourquoi mon alternateur fait-il ce bruit étrange ?")
                        .font(.system(size: 15))
                        .foregroundColor(theme.textSecondary.opacity(0.6))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                }
                
                TextField("", text: $title, axis: .vertical)
                    .lineLimit(2)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(theme.textPrimary)
                    .padding(16)
                    .background(theme.surfaceColor)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                title.count < 10 && !title.isEmpty ? Color.red.opacity(0.6) :
                                title.isEmpty ? theme.borderColor : theme.primaryColor.opacity(0.5),
                                lineWidth: 2
                            )
                    )
            }
            
            HStack {
                if !title.isEmpty && title.count < 10 {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(.system(size: 11))
                            .imageScale(.small)
                        Text("Minimum 10 caractères")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(.red)
                } else {
                    Spacer()
                }
                
                Text("\(title.count) caractères")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(theme.textSecondary)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(theme.cardColor)
                .shadow(color: theme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
    
    // MARK: - Description Section
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Description détaillée")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            ZStack(alignment: .topLeading) {
                if content.isEmpty {
                    Text("Décrivez votre problème ou question en détail. Plus vous êtes précis, plus les réponses seront pertinentes...")
                        .font(.system(size: 15))
                        .foregroundColor(theme.textSecondary.opacity(0.6))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                }
                
                TextEditor(text: $content)
                    .font(.system(size: 15))
                    .foregroundColor(theme.textPrimary)
                    .frame(minHeight: 140)
                    .scrollContentBackground(.hidden)
                    .padding(12)
                    .background(theme.surfaceColor)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                content.count < 20 && !content.isEmpty ? Color.red.opacity(0.6) :
                                content.isEmpty ? theme.borderColor : theme.primaryColor.opacity(0.5),
                                lineWidth: 2
                            )
                    )
            }
            
            HStack {
                if !content.isEmpty && content.count < 20 {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(.system(size: 11))
                            .imageScale(.small)
                        Text("Minimum 20 caractères")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(.red)
                } else {
                    Spacer()
                }
                
                Text("\(content.count) caractères")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(theme.textSecondary)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(theme.cardColor)
                .shadow(color: theme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
    
    // MARK: - Submit Button
    private var submitButton: some View {
        Button {
            submitQuestion()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 18, weight: .bold))
                    .imageScale(.medium)
                Text("Publier la discussion")
                    .font(.system(size: 18, weight: .bold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background {
                if canSubmit {
                    theme.accentGradient
                } else {
                    LinearGradient(
                        colors: [Color.gray.opacity(0.4), Color.gray.opacity(0.3)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                }
            }
            .cornerRadius(16)
            .shadow(
                color: canSubmit ? theme.shadowColor.opacity(0.4) : Color.clear,
                radius: canSubmit ? 12 : 0,
                x: 0,
                y: canSubmit ? 6 : 0
            )
        }
        .disabled(!canSubmit)
    }
    
    // MARK: - Symptom Type
    private var symptomTypeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Type de symptôme")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedSymptom = nil
                        }
                    } label: {
                        Text("Aucun")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(selectedSymptom == nil ? .white : theme.textPrimary)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .background(selectedSymptom == nil ? theme.primaryColor : theme.surfaceColor)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(selectedSymptom == nil ? Color.clear : theme.borderColor, lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    ForEach(SymptomType.allCases, id: \.self) { symptom in
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedSymptom = symptom
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: symptom.icon)
                                    .font(.system(size: 14))
                                    .imageScale(.small)
                                Text(symptom.rawValue)
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .foregroundColor(selectedSymptom == symptom ? .white : theme.textPrimary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(selectedSymptom == symptom ? theme.primaryColor : theme.surfaceColor)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(selectedSymptom == symptom ? Color.clear : theme.borderColor, lineWidth: 1.5)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(theme.cardColor)
                .shadow(color: theme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
    
    // MARK: - Conditions
    private var conditionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Conditions d'apparition")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            VStack(spacing: 16) {
                // Temperature
                VStack(alignment: .leading, spacing: 10) {
                    Text("Température")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(theme.textSecondary)
                    
                    Picker("Température", selection: $temperatureCondition) {
                        Text("Non spécifié").tag(nil as DiscussionConditions.TemperatureCondition?)
                        ForEach([DiscussionConditions.TemperatureCondition.cold, .hot, .both], id: \.self) { temp in
                            Text(temp.rawValue).tag(temp as DiscussionConditions.TemperatureCondition?)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                // Vehicle State
                VStack(alignment: .leading, spacing: 10) {
                    Text("État du véhicule")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(theme.textSecondary)
                    
                    Picker("État", selection: $vehicleState) {
                        Text("Non spécifié").tag(nil as DiscussionConditions.VehicleState?)
                        ForEach([DiscussionConditions.VehicleState.running, .stopped, .starting], id: \.self) { state in
                            Text(state.rawValue).tag(state as DiscussionConditions.VehicleState?)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(height: 48)
                    .padding(.horizontal, 14)
                    .background(theme.surfaceColor)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(theme.borderColor, lineWidth: 1.5)
                    )
                }
                
                // Speed
                VStack(alignment: .leading, spacing: 10) {
                    Text("Vitesse / Conditions")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(theme.textSecondary)
                    
                    TextField("Ex: à 60 km/h, au ralenti", text: $speed)
                        .font(.system(size: 15))
                        .foregroundColor(theme.textPrimary)
                        .padding(14)
                        .background(theme.surfaceColor)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(theme.borderColor, lineWidth: 1.5)
                        )
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(theme.cardColor)
                .shadow(color: theme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
    
    // MARK: - Photos
    private var photosSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Photos (optionnel)")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(selectedPhotos.enumerated()), id: \.offset) { index, photo in
                        ZStack(alignment: .topTrailing) {
                            Image(uiImage: photo)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 110, height: 110)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            
                            Button {
                                withAnimation(.spring(response: 0.3)) {
                                    let idx = index
                                    if idx < selectedPhotos.count {
                                        selectedPhotos.remove(at: idx)
                                    }
                                }
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(.white)
                                    .background(Color.black.opacity(0.6))
                                    .clipShape(Circle())
                            }
                            .padding(6)
                        }
                    }
                    
                    if selectedPhotos.count < 5 {
                        Button {
                            showImagePicker = true
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(theme.surfaceColor)
                                    .frame(width: 110, height: 110)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(theme.borderColor, style: StrokeStyle(lineWidth: 2, dash: [5, 5]))
                                    )
                                
                                VStack(spacing: 8) {
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 28))
                                        .imageScale(.large)
                                    Text("Ajouter")
                                        .font(.system(size: 13, weight: .semibold))
                                }
                                .foregroundColor(theme.textSecondary)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(theme.cardColor)
                .shadow(color: theme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
    
    // MARK: - Similar Discussions Alert
    private var similarDiscussionsAlert: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 18))
                    .foregroundColor(theme.primaryColor)
                    .imageScale(.medium)
                
                Text("Discussions similaires")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(theme.textPrimary)
            }
            
            Text("Vérifiez si votre question n'a pas déjà été posée :")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
            
            VStack(spacing: 10) {
                ForEach(similarDiscussions.prefix(3)) { discussion in
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "bubble.left.and.bubble.right.fill")
                                .font(.system(size: 16))
                                .foregroundColor(theme.primaryColor)
                                .imageScale(.medium)
                            
                            VStack(alignment: .leading, spacing: 6) {
                                Text(discussion.title)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                                
                                HStack(spacing: 6) {
                                    Image(systemName: "person.2.fill")
                                        .font(.system(size: 11))
                                        .imageScale(.small)
                                    Text("\(discussion.answerCount) réponses")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(theme.textSecondary)
                                }
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(theme.textSecondary)
                        }
                        .padding(14)
                        .background(theme.surfaceColor)
                        .cornerRadius(12)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(theme.primaryColor.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(theme.primaryColor.opacity(0.3), lineWidth: 1.5)
                )
        )
    }
    
    // MARK: - Submit
    private func submitQuestion() {
        guard let userId = userManager.currentUser?.id,
              let userName = userManager.currentUser?.fullName ?? userManager.currentUser?.email else {
            return
        }
        
        let conditions = (temperatureCondition != nil || vehicleState != nil || !speed.isEmpty) ?
            DiscussionConditions(temperature: temperatureCondition, state: vehicleState, speed: speed.isEmpty ? nil : speed) : nil
        
        let photoData = selectedPhotos.compactMap { $0.jpegData(compressionQuality: 0.8) }
        
        let discussion = Discussion(
            partId: partId,
            vehicleId: nil,
            authorId: userId,
            authorName: userName,
            title: title,
            content: content,
            symptomType: selectedSymptom,
            conditions: conditions,
            category: selectedCategory,
            photos: photoData
        )
        
        discussionService.createDiscussion(discussion)
        dismiss()
    }
}
