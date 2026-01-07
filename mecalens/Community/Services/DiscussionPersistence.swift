//
//  DiscussionPersistence.swift
//  mecaLens1
//
//  Persistance des discussions et réponses
//

import Foundation

@MainActor
class DiscussionPersistence: ObservableObject {
    static let shared = DiscussionPersistence()
    
    private let discussionsFileName = "discussions.json"
    private let answersFileName = "answers.json"
    private let confirmationsFileName = "answer_confirmations.json"
    
    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private init() {}
    
    // MARK: - Discussions
    func saveDiscussions(_ discussions: [Discussion]) {
        let url = documentsURL.appendingPathComponent(discussionsFileName)
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(discussions)
            try data.write(to: url)
        } catch {
            print("Error saving discussions: \(error)")
        }
    }
    
    func loadDiscussions() -> [Discussion] {
        let url = documentsURL.appendingPathComponent(discussionsFileName)
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([Discussion].self, from: data)
        } catch {
            print("Error loading discussions: \(error)")
            return []
        }
    }
    
    // MARK: - Answers
    func saveAnswers(_ answers: [Answer]) {
        let url = documentsURL.appendingPathComponent(answersFileName)
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(answers)
            try data.write(to: url)
        } catch {
            print("Error saving answers: \(error)")
        }
    }
    
    func loadAnswers() -> [Answer] {
        let url = documentsURL.appendingPathComponent(answersFileName)
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([Answer].self, from: data)
        } catch {
            print("Error loading answers: \(error)")
            return []
        }
    }
    
    // MARK: - Confirmations
    func saveConfirmations(_ confirmations: [AnswerConfirmation]) {
        let url = documentsURL.appendingPathComponent(confirmationsFileName)
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(confirmations)
            try data.write(to: url)
        } catch {
            print("Error saving confirmations: \(error)")
        }
    }
    
    func loadConfirmations() -> [AnswerConfirmation] {
        let url = documentsURL.appendingPathComponent(confirmationsFileName)
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([AnswerConfirmation].self, from: data)
        } catch {
            print("Error loading confirmations: \(error)")
            return []
        }
    }
}

