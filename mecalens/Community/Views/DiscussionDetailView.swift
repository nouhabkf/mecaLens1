//
//  DiscussionDetailView.swift
//  mecaLens1
//
//  Vue de détail d'une discussion avec réponses
//

import SwiftUI

struct DiscussionDetailView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @State var discussion: Discussion
    @StateObject private var discussionService = DiscussionService.shared
    @StateObject private var userManager = UserManager.shared
    
    @State private var showAddAnswer = false
    @State private var answerText = ""
    @State private var selectedAnswerType: AnswerType = .experience
    @State private var selectedPhotos: [UIImage] = []
    @State private var showImagePicker = false
    
    var answers: [Answer] {
        discussionService.getAnswers(for: discussion.id)
    }
    
    var currentUserId: String? {
        userManager.currentUser?.id
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Discussion Header
                        discussionHeader
                        
                        // Photos
                        if !discussion.photos.isEmpty {
                            photosSection(discussion.photoImages)
                        }
                        
                        // Conditions (si présentes)
                        if let conditions = discussion.conditions {
                            conditionsCard(conditions)
                        }
                        
                        // Answers Section
                        answersSection
                        
                        // Add Answer Button
                        if !discussion.isResolved {
                            addAnswerButton
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Discussion")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showAddAnswer) {
                AddAnswerView(discussion: discussion)
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
            .onAppear {
                discussionService.incrementViewCount(for: discussion.id)
            }
        }
    }
    
    // MARK: - Discussion Header
    private var discussionHeader: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                ZStack {
                    Circle()
                        .fill(discussion.category == .question ? theme.primaryColor.opacity(0.15) : Color.orange.opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: discussion.category.icon)
                        .font(.system(size: 24))
                        .foregroundColor(discussion.category == .question ? theme.primaryColor : .orange)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(discussion.title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    HStack(spacing: 12) {
                        Text(discussion.authorName)
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                        
                        Text("•")
                            .foregroundColor(theme.textSecondary)
                        
                        Text(formatDate(discussion.createdAt))
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                    }
                }
                
                Spacer()
                
                if discussion.isResolved {
                    VStack(spacing: 4) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.green)
                        Text("Résolu")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.green)
                    }
                }
            }
            
            Text(discussion.content)
                .font(.system(size: 15))
                .foregroundColor(theme.textSecondary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            
            // Stats
            HStack(spacing: 20) {
                Label("\(discussion.viewCount)", systemImage: "eye.fill")
                    .font(.system(size: 13))
                    .foregroundColor(theme.textSecondary)
                
                Label("\(discussion.answerCount)", systemImage: "bubble.left.fill")
                    .font(.system(size: 13))
                    .foregroundColor(theme.textSecondary)
                
                if let symptom = discussion.symptomType {
                    Label(symptom.rawValue, systemImage: symptom.icon)
                        .font(.system(size: 13))
                        .foregroundColor(theme.textSecondary)
                }
            }
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(20)
        .shadow(color: theme.shadowColor, radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Conditions Card
    private func conditionsCard(_ conditions: DiscussionConditions) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(theme.primaryColor)
                
                Text("Conditions d'apparition")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                if let temp = conditions.temperature {
                    Label(temp.rawValue, systemImage: "thermometer")
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                }
                
                if let state = conditions.state {
                    Label(state.rawValue, systemImage: "car.fill")
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                }
                
                if let speed = conditions.speed {
                    Label(speed, systemImage: "gauge")
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.surfaceColor)
        .cornerRadius(12)
    }
    
    // MARK: - Answers Section
    private var answersSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Réponses (\(answers.count))")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                Spacer()
            }
            
            if answers.isEmpty {
                emptyAnswersView
            } else {
                ForEach(answers) { answer in
                    AnswerCard(discussionService: discussionService, answer: answer, discussion: $discussion, currentUserId: currentUserId)
                        .environmentObject(theme)
                        .environmentObject(discussionService)
                }
            }
        }
    }
    
    // MARK: - Empty Answers
    private var emptyAnswersView: some View {
        VStack(spacing: 12) {
            Image(systemName: "bubble.left.fill")
                .font(.system(size: 40))
                .foregroundColor(theme.textSecondary.opacity(0.5))
            
            Text("Aucune réponse")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            Text("Soyez le premier à répondre")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
    
    // MARK: - Add Answer Button
    private var addAnswerButton: some View {
        Button {
            showAddAnswer = true
        } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("Ajouter une réponse")
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(theme.accentGradient)
            .cornerRadius(15)
            .shadow(color: theme.shadowColor, radius: 10, x: 0, y: 5)
        }
    }
    
    // MARK: - Photos Section
    private func photosSection(_ images: [UIImage]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(0..<images.count, id: \.self) { index in
                    Image(uiImage: images[index])
                        .resizable()
                        .scaledToFill()
                        .frame(width: 200, height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Answer Card
struct AnswerCard: View {
    @EnvironmentObject var theme: ThemeManager
    @ObservedObject var discussionService: DiscussionService
    
    let answer: Answer
    @Binding var discussion: Discussion
    let currentUserId: String?
    
    @State private var showConfirmAlert = false
    
    var hasConfirmed: Bool {
        guard let userId = currentUserId else { return false }
        return discussionService.confirmations.contains { $0.answerId == answer.id && $0.userId == userId }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                ZStack {
                    Circle()
                        .fill(answer.answerType.color.opacity(0.15))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: answer.answerType.icon)
                        .font(.system(size: 18))
                        .foregroundColor(answer.answerType.color)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(answer.answerType.rawValue)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(answer.answerType.color)
                        
                        if answer.isConfirmed {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.green)
                        }
                    }
                    
                    HStack(spacing: 8) {
                        Text(answer.authorName)
                            .font(.system(size: 12))
                            .foregroundColor(theme.textSecondary)
                        
                        Text("•")
                            .foregroundColor(theme.textSecondary)
                        
                        Text(formatDate(answer.createdAt))
                            .font(.system(size: 12))
                            .foregroundColor(theme.textSecondary)
                    }
                }
                
                Spacer()
                
                // Confirm Button
                if let userId = currentUserId, userId != answer.authorId {
                    Button {
                        if !hasConfirmed {
                            showConfirmAlert = true
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: hasConfirmed ? "checkmark.seal.fill" : "checkmark.seal")
                                .font(.system(size: 14))
                            Text("\(answer.confirmationCount)")
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundColor(hasConfirmed ? .green : theme.textSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(hasConfirmed ? Color.green.opacity(0.15) : theme.surfaceColor)
                        .cornerRadius(8)
                    }
                }
            }
            
            // Content
            Text(answer.content)
                .font(.system(size: 15))
                .foregroundColor(theme.textSecondary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            
            // Photos
            if !answer.photos.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(0..<answer.photoImages.count, id: \.self) { index in
                            Image(uiImage: answer.photoImages[index])
                                .resizable()
                                .scaledToFill()
                                .frame(width: 150, height: 150)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
            }
            
            // Mark as Resolved (si auteur de la discussion)
            if let userId = currentUserId,
               userId == discussion.authorId,
               !discussion.isResolved {
                Button {
                    discussionService.markAsResolved(discussionId: discussion.id, answerId: answer.id)
                    if let updated = discussionService.getDiscussion(discussion.id) { discussion = updated }

                } label: {
                    HStack {
                        Image(systemName: "checkmark.seal.fill")
                        Text("Marquer comme résolu")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.green)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.green.opacity(0.15))
                    .cornerRadius(10)
                }
            }
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(answer.isConfirmed ? Color.green.opacity(0.3) : theme.borderColor, lineWidth: answer.isConfirmed ? 2 : 1)
        )
        .shadow(color: theme.shadowColor, radius: 6, x: 0, y: 3)
        .alert("Confirmer cette réponse ?", isPresented: $showConfirmAlert) {
            Button("Confirmer") {
                if let userId = currentUserId {
                    discussionService.confirmAnswer(answer.id, userId: userId)
                }
            }
            Button("Annuler", role: .cancel) { }
        } message: {
            Text("Cette réponse vous a-t-elle aidé ?")
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Add Answer View
struct AddAnswerView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    let discussion: Discussion
    @StateObject private var discussionService = DiscussionService.shared
    @StateObject private var userManager = UserManager.shared
    
    @State private var content = ""
    @State private var selectedAnswerType: AnswerType = .experience
    @State private var selectedPhotos: [UIImage] = []
    @State private var showImagePicker = false
    
    var canSubmit: Bool {
        !content.isEmpty && content.count >= 20
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Answer Type
                        answerTypeSection
                        
                        // Content
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Votre réponse")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(theme.textPrimary)
                            
                            TextEditor(text: $content)
                                .foregroundColor(theme.textPrimary)
                                .frame(minHeight: 200)
                                .padding(12)
                                .background(theme.cardColor)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(content.count < 20 && !content.isEmpty ? Color.red.opacity(0.5) : theme.borderColor, lineWidth: 1)
                                )
                            
                            if !content.isEmpty && content.count < 20 {
                                Text("Minimum 20 caractères")
                                    .font(.system(size: 12))
                                    .foregroundColor(.red)
                            }
                            
                            Text("\(content.count) caractères")
                                .font(.system(size: 12))
                                .foregroundColor(theme.textSecondary)
                        }
                        
                        // Photos
                        photosSection
                        
                        // Submit
                        Button {
                            submitAnswer()
                        } label: {
                            HStack {
                                Image(systemName: "paperplane.fill")
                                Text("Publier la réponse")
                            }
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background { if canSubmit { theme.accentGradient } else { Color.gray.opacity(0.5) } }
                            .cornerRadius(15)
                        }
                        .disabled(!canSubmit)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Nouvelle réponse")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Annuler") {
                        dismiss()
                    }
                    .foregroundColor(theme.primaryColor)
                }
            }
            .sheet(isPresented: $showImagePicker) {
                AddContentImagePicker(selectedImage: Binding(
                    get: { selectedPhotos.first },
                    set: { if let img = $0 { selectedPhotos.append(img) } }
                ))
            }
        }
    }
    
    // MARK: - Answer Type Section
    private var answerTypeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Type de réponse")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(AnswerType.allCases, id: \.self) { type in
                        Button {
                            selectedAnswerType = type
                        } label: {
                            VStack(spacing: 8) {
                                ZStack {
                                    Circle()
                                        .fill(selectedAnswerType == type ? type.color : type.color.opacity(0.2))
                                        .frame(width: 50, height: 50)
                                    
                                    Image(systemName: type.icon)
                                        .font(.system(size: 22))
                                        .foregroundColor(selectedAnswerType == type ? .white : type.color)
                                }
                                
                                Text(type.rawValue)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(theme.textPrimary)
                            }
                            .frame(width: 100)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Photos Section
    private var photosSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Photos de preuve (optionnel)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(selectedPhotos.enumerated()), id: \.offset) { index, photo in
                        ZStack(alignment: .topTrailing) {
                            Image(uiImage: photo)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            
                            Button {
                                selectedPhotos.remove(at: index)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.white)
                                    .background(Color.black.opacity(0.5))
                                    .clipShape(Circle())
                            }
                            .padding(4)
                        }
                    }
                    
                    Button {
                        showImagePicker = true
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(theme.surfaceColor)
                                .frame(width: 100, height: 100)
                            
                            VStack(spacing: 6) {
                                Image(systemName: "camera.fill")
                                    .font(.system(size: 24))
                                Text("Ajouter")
                                    .font(.system(size: 12))
                            }
                            .foregroundColor(theme.textSecondary)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Submit
    private func submitAnswer() {
        guard let userId = userManager.currentUser?.id,
              let userName = userManager.currentUser?.email else {
            return
        }
        
        let photoData = selectedPhotos.compactMap { $0.jpegData(compressionQuality: 0.8) }
        
        let answer = Answer(
            discussionId: discussion.id,
            authorId: userId,
            authorName: userName,
            content: content,
            answerType: selectedAnswerType,
            photos: photoData
        )
        
        discussionService.addAnswer(answer)
        dismiss()
    }
}

