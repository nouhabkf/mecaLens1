//
//  CourseDetailView.swift
//  mecaLens1
//
//  Vue détaillée d'un cours avec contenu complet
//

import SwiftUI

struct CourseDetailView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    let course: Course
    
    @StateObject private var contentService = CourseContentService.shared
    @State private var courseContent: CourseContent?
    @State private var isLoading = true
    @State private var currentModuleIndex = 0
    @State private var showSummary = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                if isLoading {
                    ProgressView()
                        .scaleEffect(1.5)
                } else if let content = courseContent {
                    ScrollView {
                        VStack(spacing: 24) {
                            // Header du cours
                            courseHeader(course)
                            
                            // Introduction
                            introductionSection(content.introduction)
                            
                            // Modules
                            modulesSection(content.modules)
                            
                            // Vidéos YouTube
                            if let videos = content.videos, !videos.isEmpty {
                                videosSection(videos)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top)
                        .padding(.bottom, 20)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.orange)
                                .imageScale(.large)
                                .accessibilityLabel("Erreur")
                            Text("Impossible de charger le contenu du cours")
                                .font(.headline)
                                .foregroundColor(theme.textPrimary)
                                .multilineTextAlignment(.center)
                            Button("Réessayer") {
                                loadCourseContent()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                    }
                }
            }
            .navigationTitle(course.title)
            .navigationBarTitleDisplayMode(.large)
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
            .sheet(isPresented: $showSummary) {
                if let content = courseContent {
                    CourseSummaryView(summary: content.summary, courseTitle: course.title)
                        .environmentObject(theme)
                }
            }
            .onAppear {
                loadCourseContent()
            }
        }
    }
    
    // MARK: - Course Header
    private func courseHeader(_ course: Course) -> some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(colorForLevel(course.level).opacity(0.2))
                    .aspectRatio(1, contentMode: .fit)
                    .frame(maxWidth: 80, maxHeight: 80)
                
                Image(systemName: course.icon)
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundColor(colorForLevel(course.level))
                    .imageScale(.large)
            }
            
            VStack(spacing: 8) {
                Text(course.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                
                HStack(spacing: 16) {
                    Label("\(course.duration) min", systemImage: "clock.fill")
                    Label(course.level.rawValue, systemImage: "chart.bar.fill")
                }
                .font(.subheadline)
                .foregroundColor(theme.textSecondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    // MARK: - Introduction Section
    private func introductionSection(_ introduction: CourseContent.CourseIntroduction) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Introduction")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(theme.textPrimary)
            
            Text(introduction.context)
                .font(.body)
                .foregroundColor(theme.textSecondary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Objectifs")
                    .font(.headline)
                    .foregroundColor(theme.textPrimary)
                
                ForEach(introduction.objectives, id: \.self) { objective in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.body)
                            .imageScale(.medium)
                        Text(objective)
                            .font(.body)
                            .foregroundColor(theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Ce que vous saurez faire")
                    .font(.headline)
                    .foregroundColor(theme.textPrimary)
                
                ForEach(introduction.learningOutcomes, id: \.self) { outcome in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.body)
                            .imageScale(.medium)
                        Text(outcome)
                            .font(.body)
                            .foregroundColor(theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    // MARK: - Modules Section
    private func modulesSection(_ modules: [CourseContent.CourseModule]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Modules pédagogiques")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            ForEach(Array(modules.enumerated()), id: \.element.id) { index, module in
                ModuleCard(module: module, moduleNumber: index + 1)
                    .environmentObject(theme)
            }
        }
    }
    
    // MARK: - Videos Section
    private func videosSection(_ videos: [CourseContent.CourseVideo]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "play.circle.fill")
                    .font(.title3)
                    .foregroundColor(.red)
                Text("Vidéos pédagogiques recommandées")
                    .font(.headline)
                    .foregroundColor(theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            ForEach(videos) { video in
                VideoCard(video: video)
                    .environmentObject(theme)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    // MARK: - Functions
    private func loadCourseContent() {
        isLoading = true
        Task {
            courseContent = await contentService.generateCourseContent(for: course)
            isLoading = false
        }
    }
    
    private func colorForLevel(_ level: Course.CourseLevel) -> Color {
        switch level {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }
}

// MARK: - Module Card
struct ModuleCard: View {
    @EnvironmentObject var theme: ThemeManager
    
    let module: CourseContent.CourseModule
    let moduleNumber: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                Text("Module \(moduleNumber)")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(theme.primaryColor)
                    .cornerRadius(8)
                
                Text(module.title)
                    .font(.headline)
                    .foregroundColor(theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                
                Spacer()
            }
            
            ForEach(module.content.indices, id: \.self) { index in
                let section = module.content[index]
                SectionView(section: section)
                    .environmentObject(theme)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
}

// MARK: - Section View
struct SectionView: View {
    @EnvironmentObject var theme: ThemeManager
    
    let section: CourseContent.CourseModule.ModuleSection
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let title = section.title {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: iconForType(section.type))
                        .foregroundColor(colorForType(section.type))
                        .font(.body)
                        .imageScale(.medium)
                    Text(title)
                        .font(.headline)
                        .foregroundColor(theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            
            Text(section.content)
                .font(.body)
                .foregroundColor(theme.textSecondary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            
            if let example = section.example {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.yellow)
                        .font(.body)
                        .imageScale(.medium)
                    Text(example)
                        .font(.subheadline)
                        .italic()
                        .foregroundColor(theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.yellow.opacity(0.1))
                .cornerRadius(8)
            }
        }
        .padding(.vertical, 8)
    }
    
    private func iconForType(_ type: CourseContent.CourseModule.ModuleSection.SectionType) -> String {
        switch type {
        case .text: return "doc.text.fill"
        case .component: return "wrench.and.screwdriver.fill"
        case .process: return "arrow.triangle.2.circlepath"
        case .concept: return "brain.head.profile"
        }
    }
    
    private func colorForType(_ type: CourseContent.CourseModule.ModuleSection.SectionType) -> Color {
        switch type {
        case .text: return .blue
        case .component: return .orange
        case .process: return .purple
        case .concept: return .green
        }
    }
}

// MARK: - Course Quiz View
struct CourseQuizView: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    let quiz: CourseContent.CourseQuiz
    let courseTitle: String
    
    @State private var currentQuestionIndex = 0
    @State private var selectedAnswers: [Int?] = []
    @State private var showExplanations = false
    @State private var score = 0
    @State private var isInitialized = false
    
    var currentQuestion: CourseContent.CourseQuiz.QuizQuestion? {
        guard !quiz.questions.isEmpty,
              currentQuestionIndex >= 0,
              currentQuestionIndex < quiz.questions.count else { return nil }
        return quiz.questions[currentQuestionIndex]
    }
    
    var hasSelectedAnswer: Bool {
        guard currentQuestionIndex >= 0,
              currentQuestionIndex < selectedAnswers.count else { return false }
        return selectedAnswers[currentQuestionIndex] != nil
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                if let question = currentQuestion {
                    ScrollView {
                        VStack(spacing: 24) {
                            // Progress
                            progressView
                            
                            // Question
                            questionCard(question)
                            
                            // Answers
                            answersList(question)
                            
                            // Navigation
                            navigationButtons
                        }
                        .padding(.horizontal)
                        .padding(.top)
                        .padding(.bottom, 20)
                    }
                } else {
                    // Results
                    ScrollView {
                        quizResults
                            .padding()
                    }
                }
            }
            .navigationTitle("Quiz")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                if !isInitialized {
                    selectedAnswers = Array(repeating: nil, count: max(quiz.questions.count, 1))
                    score = 0
                    currentQuestionIndex = 0
                    isInitialized = true
                }
            }
        }
    }
    
    private var progressView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Question \(currentQuestionIndex + 1)/\(quiz.questions.count)")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(theme.textSecondary)
            
            ProgressView(value: Double(currentQuestionIndex + 1), total: Double(quiz.questions.count))
                .progressViewStyle(LinearProgressViewStyle(tint: theme.primaryColor))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func questionCard(_ question: CourseContent.CourseQuiz.QuizQuestion) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(question.question)
                .font(.headline)
                .foregroundColor(theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    private func answersList(_ question: CourseContent.CourseQuiz.QuizQuestion) -> some View {
        VStack(spacing: 12) {
            ForEach(Array(question.answers.enumerated()), id: \.offset) { index, answer in
                let isSelected = selectedAnswers[currentQuestionIndex] == index
                let isCorrect = index == question.correctAnswerIndex
                let showResult = showExplanations
                
                Button {
                    if !showExplanations && currentQuestionIndex < selectedAnswers.count {
                        // Si on change d'avis, décrémenter le score si l'ancienne réponse était correcte
                        if let oldIndex = selectedAnswers[currentQuestionIndex],
                           oldIndex < question.answers.count,
                           oldIndex == question.correctAnswerIndex {
                            score = max(0, score - 1)
                        }
                        
                        selectedAnswers[currentQuestionIndex] = index
                        
                        // Incrémenter le score si la nouvelle réponse est correcte
                        if isCorrect && index < question.answers.count {
                            score += 1
                        }
                    }
                } label: {
                    HStack {
                        Text(answer)
                            .font(.body)
                            .foregroundColor(
                                showResult ? (isCorrect ? .white : (isSelected ? .white : theme.textSecondary)) : theme.textSecondary
                            )
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Spacer()
                        
                        if showResult && isCorrect {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.white)
                                .font(.body)
                                .imageScale(.medium)
                        } else if showResult && isSelected && !isCorrect {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.white)
                                .font(.body)
                                .imageScale(.medium)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        showResult ? (isCorrect ? Color.green : (isSelected ? Color.red : theme.cardColor)) : (isSelected ? theme.primaryColor.opacity(0.2) : theme.cardColor)
                    )
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? theme.primaryColor : Color.clear, lineWidth: 2)
                    )
                }
                .disabled(showExplanations)
            }
            
            if showExplanations {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(.blue)
                        .font(.body)
                        .imageScale(.medium)
                    Text(question.explanation)
                        .font(.subheadline)
                        .foregroundColor(theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
            }
        }
    }
    
    private var navigationButtons: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                if currentQuestionIndex > 0 {
                    Button {
                        currentQuestionIndex -= 1
                        showExplanations = false
                    } label: {
                        Text("Précédent")
                            .font(.body)
                            .foregroundColor(theme.primaryColor)
                            .padding(.horizontal)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity)
                            .background(theme.primaryColor.opacity(0.15))
                            .cornerRadius(10)
                    }
                }
                
                Button {
                    if showExplanations {
                        if currentQuestionIndex < quiz.questions.count - 1 {
                            currentQuestionIndex += 1
                            showExplanations = false
                        } else {
                            // Passer aux résultats
                            currentQuestionIndex = quiz.questions.count
                        }
                    } else {
                        if hasSelectedAnswer {
                            showExplanations = true
                        }
                    }
                } label: {
                    Text(buttonText)
                        .font(.body)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity)
                        .background {
                            if hasSelectedAnswer || showExplanations {
                                theme.accentGradient
                            } else {
                                theme.accentGradient.opacity(0.5)
                            }
                        }
                        .cornerRadius(10)
                }
                .disabled(!hasSelectedAnswer && !showExplanations)
            }
        }
    }
    
    private var buttonText: String {
        if showExplanations {
            if currentQuestionIndex < quiz.questions.count - 1 {
                return "Question suivante"
            } else {
                return "Voir les résultats"
            }
        } else {
            return "Vérifier la réponse"
        }
    }
    
    private var quizResults: some View {
        VStack(spacing: 24) {
            Image(systemName: score >= quiz.questions.count / 2 ? "trophy.fill" : "star.fill")
                .font(.system(size: 60))
                .imageScale(.large)
                .foregroundStyle(
                    LinearGradient(
                        colors: score >= quiz.questions.count / 2 ? [.yellow, .orange] : [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .accessibilityLabel(score >= quiz.questions.count / 2 ? "Trophée" : "Étoile")
            
            Text(score >= quiz.questions.count / 2 ? "Quiz terminé !" : "Bien essayé !")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(theme.textPrimary)
                .multilineTextAlignment(.center)
            
            VStack(spacing: 8) {
                Text("Score : \(score)/\(quiz.questions.count)")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(theme.primaryColor)
                
                Text("Taux de réussite : \(Int((Double(score) / Double(max(quiz.questions.count, 1))) * 100))%")
                    .font(.body)
                    .foregroundColor(theme.textSecondary)
            }
            
            // Message selon le score
            Text(score >= quiz.questions.count / 2 ? 
                 "Excellent travail ! Vous maîtrisez bien les concepts." :
                 "Continuez à réviser les modules pour améliorer votre score.")
                .font(.subheadline)
                .foregroundColor(theme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            
            VStack(spacing: 12) {
                Button {
                    // Réinitialiser le quiz
                    currentQuestionIndex = 0
                    selectedAnswers = Array(repeating: nil, count: quiz.questions.count)
                    score = 0
                    showExplanations = false
                } label: {
                    Text("Refaire")
                        .font(.body)
                        .foregroundColor(theme.primaryColor)
                        .padding(.horizontal)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity)
                        .background(theme.primaryColor.opacity(0.15))
                        .cornerRadius(10)
                }
                
                Button {
                    dismiss()
                } label: {
                    Text("Terminer")
                        .font(.body)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity)
                        .background(theme.accentGradient)
                        .cornerRadius(10)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
}

// MARK: - Course Summary View
struct CourseSummaryView: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    let summary: CourseContent.CourseSummary
    let courseTitle: String
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        Text("Résumé du cours")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(theme.textPrimary)
                            .multilineTextAlignment(.center)
                        
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Points clés à retenir")
                                .font(.headline)
                                .foregroundColor(theme.textPrimary)
                            
                            ForEach(summary.keyPoints, id: \.self) { point in
                                HStack(alignment: .top, spacing: 12) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                        .font(.body)
                                        .imageScale(.medium)
                                    Text(point)
                                        .font(.body)
                                        .foregroundColor(theme.textSecondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(theme.cardColor)
                        .cornerRadius(16)
                        
                        // Message motivant
                        VStack(spacing: 12) {
                            Image(systemName: "heart.fill")
                                .font(.title)
                                .imageScale(.large)
                                .foregroundColor(.red)
                            
                            Text(summary.motivationalMessage)
                                .font(.body)
                                .foregroundColor(theme.textSecondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(theme.cardColor)
                        .cornerRadius(16)
                        
                        Button {
                            dismiss()
                        } label: {
                            Text("Continuer")
                                .font(.body)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(theme.accentGradient)
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("Résumé")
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

// MARK: - Video Card
struct VideoCard: View {
    @EnvironmentObject var theme: ThemeManager
    let video: CourseContent.CourseVideo
    
    var body: some View {
                VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                // Thumbnail YouTube
                AsyncImage(url: URL(string: "https://img.youtube.com/vi/\(video.youtubeId)/mqdefault.jpg")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    ZStack {
                        Color.gray.opacity(0.3)
                        Image(systemName: "play.circle.fill")
                            .font(.title2)
                            .imageScale(.large)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                .frame(width: 120, height: 67)
                .cornerRadius(8)
                .overlay(
                    Image(systemName: "play.fill")
                        .font(.body)
                        .imageScale(.medium)
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Color.black.opacity(0.6))
                        .clipShape(Circle())
                )
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(video.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(theme.textPrimary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    if let duration = video.duration {
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.caption)
                                .imageScale(.small)
                            Text(duration)
                                .font(.caption)
                        }
                        .foregroundColor(theme.textSecondary)
                    }
                }
                
                Spacer()
            }
            
            Text(video.description)
                .font(.caption)
                .foregroundColor(theme.textSecondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
        .onTapGesture {
            openYouTubeVideo(video.youtubeId)
        }
    }
    
    private func openYouTubeVideo(_ videoId: String) {
        if let url = URL(string: "https://www.youtube.com/watch?v=\(videoId)") {
            UIApplication.shared.open(url)
        }
    }
}
