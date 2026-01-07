//
//  RecentPartsStore.swift
//  MecaLens
//
//  Store pour gérer les pièces vues récemment
//

import Foundation
import SwiftUI

@MainActor
final class RecentPartsStore: ObservableObject {
    static let shared = RecentPartsStore()
    
    @Published private(set) var recentParts: [RecentPart] = []
    
    private let defaults: UserDefaults
    private let key = "recentParts"
    private let maxRecentParts = 20 // Limite de 20 pièces récentes
    
    struct RecentPart: Identifiable, Codable {
        let id: String
        let name: String
        let category: String
        let dateViewed: Date
        let imageURLs: [String]
        let description: String?
        let tags: [String]
        
        init(id: String, name: String, category: String, imageURLs: [String] = [], description: String? = nil, tags: [String] = []) {
            self.id = id
            self.name = name
            self.category = category
            self.dateViewed = Date()
            self.imageURLs = imageURLs
            self.description = description
            self.tags = tags
        }
    }
    
    private init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }
    
    func addPart(_ part: RecentPart) {
        // Supprimer si déjà présent (pour éviter les doublons)
        recentParts.removeAll { $0.id == part.id }
        
        // Ajouter au début
        recentParts.insert(part, at: 0)
        
        // Limiter à maxRecentParts
        if recentParts.count > maxRecentParts {
            recentParts = Array(recentParts.prefix(maxRecentParts))
        }
        
        persist()
    }
    
    func addPart(id: String, name: String, category: String, imageURLs: [String] = [], description: String? = nil, tags: [String] = []) {
        let part = RecentPart(id: id, name: name, category: category, imageURLs: imageURLs, description: description, tags: tags)
        addPart(part)
    }
    
    func removePart(id: String) {
        recentParts.removeAll { $0.id == id }
        persist()
    }
    
    func clearAll() {
        recentParts.removeAll()
        persist()
    }
    
    private func load() {
        guard let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([RecentPart].self, from: data) else {
            return
        }
        recentParts = decoded
    }
    
    private func persist() {
        if let encoded = try? JSONEncoder().encode(recentParts) {
            defaults.set(encoded, forKey: key)
        }
    }
    
    // Formater la date pour l'affichage
    func formattedDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

