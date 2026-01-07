//
//  MechanicalQuizView.swift
//  mecaLens1
//
//  Quiz mécanique intelligent avec IA adaptative
//

import SwiftUI

struct MechanicalQuizView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @StateObject private var aiService = GameAIService.shared
    @StateObject private var gameState = QuizGameState()
    
    @State private var selectedAnswerIndex: Int? = nil
    @State private var showExplanation = false
    @State private var explanationText = ""
    @State private var isCorrect = false
    @State private var showResult = false
    
    var currentQuestion: MechanicalQuizQuestion? {
        gameState.currentQuestion
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                if gameState.isCompleted {
                    ScrollView {
                        quizCompletedView
                            .padding()
                    }
                } else if let question = currentQuestion {
                    ScrollView {
                        VStack(spacing: 24) {
                            // Header avec score
                            quizHeader
                            
                            // Question
                            questionCard(question)
                            
                            // Réponses
                            answersList(question)
                            
                            // Bouton suivant
                            if selectedAnswerIndex != nil {
                                nextButton
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top)
                        .padding(.bottom, 20)
                    }
                } else {
                    ProgressView()
                        .scaleEffect(1.5)
                }
            }
            .navigationTitle("Quiz Mécanique")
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
            .onAppear {
                gameState.startQuiz()
            }
        }
    }
    
    // MARK: - Quiz Header
    private var quizHeader: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Question \(gameState.currentQuestionIndex + 1)/\(gameState.totalQuestions)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(theme.textSecondary)
                    
                    ProgressView(value: Double(gameState.currentQuestionIndex + 1), total: Double(gameState.totalQuestions))
                        .progressViewStyle(LinearProgressViewStyle(tint: theme.primaryColor))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.body)
                            .imageScale(.medium)
                        Text("\(gameState.score)")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(theme.textPrimary)
                    }
                    
                    Text("Niveau: \(gameState.userLevel)")
                        .font(.caption)
                        .foregroundColor(theme.textSecondary)
                }
            }
            
            // Badge de catégorie
            if let question = currentQuestion {
                HStack {
                    Label(question.category.rawValue, systemImage: iconForCategory(question.category))
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(theme.primaryColor)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(theme.primaryColor.opacity(0.15))
                        .cornerRadius(12)
                    
                    Label(question.difficulty.rawValue, systemImage: "chart.bar.fill")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(colorForDifficulty(question.difficulty))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(colorForDifficulty(question.difficulty).opacity(0.15))
                        .cornerRadius(12)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    // MARK: - Question Card
    private func questionCard(_ question: MechanicalQuizQuestion) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(question.question)
                .font(.headline)
                .foregroundColor(theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            
            if let imageName = question.imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 200)
                    .cornerRadius(12)
                    .accessibilityLabel("Image pour la question")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(theme.cardColor)
        .cornerRadius(16)
        .shadow(color: theme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Answers List
    private func answersList(_ question: MechanicalQuizQuestion) -> some View {
        VStack(spacing: 12) {
            ForEach(Array(question.answers.enumerated()), id: \.offset) { index, answer in
                AnswerButton(
                    answer: answer,
                    index: index,
                    isSelected: selectedAnswerIndex == index,
                    isCorrect: isCorrect && selectedAnswerIndex == index && index == question.correctAnswerIndex,
                    isWrong: !isCorrect && selectedAnswerIndex == index && index != question.correctAnswerIndex,
                    showCorrect: showExplanation && index == question.correctAnswerIndex
                ) {
                    selectAnswer(index: index, question: question)
                }
                .environmentObject(theme)
            }
        }
    }
    
    // MARK: - Next Button
    private var nextButton: some View {
        Button {
            if showExplanation {
                nextQuestion()
            } else {
                showExplanationForCurrentQuestion()
            }
        } label: {
            HStack {
                Text(showExplanation ? "Question suivante" : "Voir l'explication")
                    .font(.body)
                    .fontWeight(.semibold)
                
                Image(systemName: showExplanation ? "arrow.right" : "lightbulb.fill")
                    .font(.body)
                    .imageScale(.medium)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(theme.accentGradient)
            .cornerRadius(12)
        }
        .disabled(selectedAnswerIndex == nil)
    }
    
    // MARK: - Quiz Completed View
    private var quizCompletedView: some View {
        VStack(spacing: 24) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 80))
                .imageScale(.large)
                .foregroundStyle(
                    LinearGradient(
                        colors: [.yellow, .orange],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .accessibilityLabel("Trophée")
            
            Text("Quiz terminé !")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(theme.textPrimary)
                .multilineTextAlignment(.center)
            
            VStack(spacing: 16) {
                StatRow(label: "Score final", value: "\(gameState.score) points", icon: "star.fill", color: .yellow)
                StatRow(label: "Réponses correctes", value: "\(gameState.correctAnswers)/\(gameState.totalQuestions)", icon: "checkmark.circle.fill", color: .green)
                StatRow(label: "Taux de réussite", value: "\(Int((Double(gameState.correctAnswers) / Double(gameState.totalQuestions)) * 100))%", icon: "chart.bar.fill", color: .blue)
                StatRow(label: "Niveau atteint", value: gameState.userLevel, icon: "medal.fill", color: .purple)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(theme.cardColor)
            .cornerRadius(16)
            
            Button {
                gameState.restartQuiz()
                selectedAnswerIndex = nil
                showExplanation = false
            } label: {
                Text("Rejouer")
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .background(theme.accentGradient)
                    .cornerRadius(12)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
    
    // MARK: - Helper Functions
    private func selectAnswer(index: Int, question: MechanicalQuizQuestion) {
        guard selectedAnswerIndex == nil else { return }
        
        selectedAnswerIndex = index
        isCorrect = index == question.correctAnswerIndex
        
        if isCorrect {
            gameState.correctAnswers += 1
            gameState.score += question.difficulty.points
        } else {
            gameState.mistakes += 1
        }
        
        gameState.updateUserLevel()
    }
    
    private func showExplanationForCurrentQuestion() {
        guard let question = currentQuestion,
              let selectedIndex = selectedAnswerIndex else { return }
        
        let selectedAnswer = question.answers[selectedIndex]
        let correctAnswer = question.answers[question.correctAnswerIndex]
        
        Task {
            explanationText = await aiService.explainQuizAnswer(
                question: question.question,
                userAnswer: selectedAnswer,
                correctAnswer: correctAnswer,
                isCorrect: isCorrect
            )
            showExplanation = true
            showResult = true
        }
    }
    
    private func nextQuestion() {
        selectedAnswerIndex = nil
        showExplanation = false
        explanationText = ""
        gameState.nextQuestion()
    }
    
    private func iconForCategory(_ category: MechanicalQuizQuestion.QuizCategory) -> String {
        switch category {
        case .engine: return "engine.fill"
        case .transmission: return "arrow.triangle.2.circlepath"
        case .braking: return "circle.hexagongrid.fill"
        case .electrical: return "bolt.fill"
        case .cooling: return "thermometer"
        case .suspension: return "arrow.triangle.swap"
        }
    }
    
    private func colorForDifficulty(_ difficulty: MechanicalQuizQuestion.DifficultyLevel) -> Color {
        switch difficulty {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }
}

// MARK: - Answer Button
struct AnswerButton: View {
    @EnvironmentObject var theme: ThemeManager
    
    let answer: String
    let index: Int
    let isSelected: Bool
    let isCorrect: Bool
    let isWrong: Bool
    let showCorrect: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Indicateur de lettre
                Text(String(Character(UnicodeScalar(65 + index)!))) // A, B, C, D
                    .font(.body)
                    .fontWeight(.bold)
                    .foregroundColor(isSelected ? .white : theme.textSecondary)
                    .frame(minWidth: 30, minHeight: 30)
                    .aspectRatio(1, contentMode: .fit)
                    .background(
                        Group {
                            if isCorrect {
                                Color.green
                            } else if isWrong {
                                Color.red
                            } else if showCorrect {
                                Color.green
                            } else if isSelected {
                                theme.primaryColor
                            } else {
                                theme.surfaceColor
                            }
                        }
                    )
                    .cornerRadius(15)
                
                Text(answer)
                    .font(.body)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundColor(isSelected ? theme.textPrimary : theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                
                Spacer()
                
                if isCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.body)
                        .imageScale(.medium)
                } else if isWrong {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                        .font(.body)
                        .imageScale(.medium)
                } else if showCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.body)
                        .imageScale(.medium)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                Group {
                    if isCorrect {
                        Color.green.opacity(0.1)
                    } else if isWrong {
                        Color.red.opacity(0.1)
                    } else if showCorrect {
                        Color.green.opacity(0.1)
                    } else if isSelected {
                        theme.primaryColor.opacity(0.1)
                    } else {
                        theme.cardColor
                    }
                }
            )
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        (isCorrect || showCorrect) ? Color.green : (isWrong ? Color.red : (isSelected ? theme.primaryColor : Color.clear)),
                        lineWidth: 2
                    )
            )
        }
        .disabled(showCorrect || isWrong || isCorrect)
    }
}

// MARK: - Stat Row
struct StatRow: View {
    let label: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.body)
                .imageScale(.medium)
                .frame(minWidth: 30)
            
            Text(label)
                .font(.body)
            
            Spacer()
            
            Text(value)
                .font(.body)
                .fontWeight(.bold)
        }
    }
}

// MARK: - Quiz Game State
@MainActor
class QuizGameState: ObservableObject {
    @Published var questions: [MechanicalQuizQuestion] = []
    @Published var currentQuestionIndex = 0
    @Published var score = 0
    @Published var correctAnswers = 0
    @Published var mistakes = 0
    @Published var isCompleted = false
    @Published var userLevel = "Débutant"
    
    var currentQuestion: MechanicalQuizQuestion? {
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }
    
    var totalQuestions: Int {
        questions.count
    }
    
    func startQuiz() {
        // Sélectionner 10 questions aléatoires adaptées au niveau
        let allQuestions = MechanicalQuizData.questions
        questions = Array(allQuestions.shuffled().prefix(10))
        currentQuestionIndex = 0
        score = 0
        correctAnswers = 0
        mistakes = 0
        isCompleted = false
        userLevel = "Débutant"
    }
    
    func nextQuestion() {
        if currentQuestionIndex < questions.count - 1 {
            currentQuestionIndex += 1
        } else {
            isCompleted = true
        }
    }
    
    func updateUserLevel() {
        let successRate = Double(correctAnswers) / Double(currentQuestionIndex + 1)
        if successRate >= 0.8 {
            userLevel = "Expert"
        } else if successRate >= 0.6 {
            userLevel = "Technicien"
        } else {
            userLevel = "Débutant"
        }
    }
    
    func restartQuiz() {
        startQuiz()
    }
}

