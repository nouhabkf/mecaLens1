//
//  DiscussionService.swift
//  mecaLens1
//
//  Service pour gérer les discussions contextuelles
//

import Foundation

@MainActor
class DiscussionService: ObservableObject {
    static let shared = DiscussionService()
    
    @Published var discussions: [Discussion] = []
    @Published var answers: [Answer] = []
    @Published var confirmations: [AnswerConfirmation] = []
    
    private let persistence = DiscussionPersistence.shared
    private let assistantService = CommunityAssistantService.shared
    
    private init() {
        loadData()
    }
    
    // MARK: - Data Loading
    func loadData() {
        discussions = persistence.loadDiscussions()
        answers = persistence.loadAnswers()
        confirmations = persistence.loadConfirmations()
    }
    
    func saveData() {
        persistence.saveDiscussions(discussions)
        persistence.saveAnswers(answers)
        persistence.saveConfirmations(confirmations)
    }
    
    // MARK: - Discussions
    func createDiscussion(_ discussion: Discussion) {
        discussions.append(discussion)
        saveData()
    }
    
    func getDiscussions(for partId: String) -> [Discussion] {
        return discussions.filter { $0.partId == partId }
            .sorted { $0.createdAt > $1.createdAt }
    }
    
    func getDiscussions(for vehicleId: UUID) -> [Discussion] {
        return discussions.filter { $0.vehicleId == vehicleId }
            .sorted { $0.createdAt > $1.createdAt }
    }
    
    func getDiscussion(_ id: UUID) -> Discussion? {
        return discussions.first { $0.id == id }
    }
    
    func updateDiscussion(_ discussion: Discussion) {
        if let index = discussions.firstIndex(where: { $0.id == discussion.id }) {
            discussions[index] = discussion
            saveData()
        }
    }
    
    func incrementViewCount(for discussionId: UUID) {
        if let index = discussions.firstIndex(where: { $0.id == discussionId }) {
            discussions[index].viewCount += 1
            saveData()
        }
    }
    
    // MARK: - Answers
    func addAnswer(_ answer: Answer) {
        answers.append(answer)
        
        // Mettre à jour le compteur de réponses
        if let index = discussions.firstIndex(where: { $0.id == answer.discussionId }) {
            discussions[index].answerCount += 1
            discussions[index].updatedAt = Date()
        }
        
        saveData()
    }
    
    func getAnswers(for discussionId: UUID) -> [Answer] {
        return answers.filter { $0.discussionId == discussionId }
            .sorted { answer1, answer2 in
                // Prioriser les réponses confirmées
                if answer1.isConfirmed != answer2.isConfirmed {
                    return answer1.isConfirmed
                }
                // Puis par nombre de confirmations
                if answer1.confirmationCount != answer2.confirmationCount {
                    return answer1.confirmationCount > answer2.confirmationCount
                }
                // Puis par date (plus récent en premier)
                return answer1.createdAt > answer2.createdAt
            }
    }
    
    func confirmAnswer(_ answerId: UUID, userId: String) {
        // Vérifier si l'utilisateur a déjà confirmé
        if confirmations.contains(where: { $0.answerId == answerId && $0.userId == userId }) {
            return
        }
        
        let confirmation = AnswerConfirmation(answerId: answerId, userId: userId)
        confirmations.append(confirmation)
        
        // Mettre à jour le compteur de confirmations
        if let index = answers.firstIndex(where: { $0.id == answerId }) {
            answers[index].confirmationCount += 1
            // Marquer comme confirmée si >= 3 confirmations
            if answers[index].confirmationCount >= 3 {
                answers[index].isConfirmed = true
            }
        }
        
        saveData()
    }
    
    func markAsResolved(discussionId: UUID, answerId: UUID) {
        if let index = discussions.firstIndex(where: { $0.id == discussionId }) {
            discussions[index].isResolved = true
            discussions[index].resolvedAnswerId = answerId
            discussions[index].updatedAt = Date()
            saveData()
        }
    }
    
    // MARK: - Social Interactions
    func toggleLike(discussionId: UUID, userId: String) {
        guard let index = discussions.firstIndex(where: { $0.id == discussionId }) else { return }
        
        if discussions[index].likedBy.contains(userId) {
            // Unlike
            discussions[index].likedBy.removeAll { $0 == userId }
            discussions[index].likeCount = max(0, discussions[index].likeCount - 1)
        } else {
            // Like
            discussions[index].likedBy.append(userId)
            discussions[index].likeCount += 1
        }
        saveData()
    }
    
    func isLiked(discussionId: UUID, userId: String) -> Bool {
        guard let discussion = discussions.first(where: { $0.id == discussionId }) else { return false }
        return discussion.likedBy.contains(userId)
    }
    
    func shareDiscussion(discussionId: UUID) {
        guard let index = discussions.firstIndex(where: { $0.id == discussionId }) else { return }
        discussions[index].shareCount += 1
        saveData()
    }
    
    // MARK: - IA Assistance
    func reformulateQuestion(_ question: String, partName: String? = nil) async -> String? {
        return await assistantService.reformulateQuestion(question, partName: partName)
    }
    
    func suggestSimilarDiscussions(_ question: String) async -> [Discussion] {
        let ids = await assistantService.suggestSimilarDiscussions(question, existingDiscussions: discussions)
        return discussions.filter { ids.contains($0.id) }
    }
    
    func summarizeDiscussion(_ discussion: Discussion) async -> String? {
        let discussionAnswers = getAnswers(for: discussion.id)
        return await assistantService.summarizeDiscussion(discussion, answers: discussionAnswers)
    }
}

