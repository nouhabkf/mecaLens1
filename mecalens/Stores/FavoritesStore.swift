//
//  FavoritesStore.swift
//  MecaLens
//

import Foundation

@MainActor
final class FavoritesStore: ObservableObject {
    @Published private(set) var favorites: Set<String> = []

    private let defaults: UserDefaults
    private let key = "carPartFavorites"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    func isFavorite(id: String) -> Bool {
        favorites.contains(id)
    }

    func toggle(id: String) {
        if favorites.contains(id) {
            favorites.remove(id)
        } else {
            favorites.insert(id)
        }
        persist()
    }

    private func load() {
        guard let stored = defaults.array(forKey: key) as? [String] else { return }
        favorites = Set(stored)
    }

    private func persist() {
        defaults.set(Array(favorites), forKey: key)
    }
}

