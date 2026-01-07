//
//  LibraryService.swift
//  mecaLens1
//
//  Service pour charger et organiser les pièces depuis carParts/pieces
//

import Foundation

// MARK: - Library Category
struct LibraryCategory: Identifiable, Hashable {
    let id: String
    let name: String
    let icon: String
    let parts: [LibraryPart]
    
    var partsCount: Int {
        parts.count
    }
}

// MARK: - Library Part
struct LibraryPart: Identifiable, Hashable {
    let id: String
    let name: String
    let category: String
    let images: [String]
    let shortDescription: String
    let longDescription: String
    let tags: [String]
    
    var primaryImage: String? {
        images.first
    }
}

// MARK: - Library Service
@MainActor
class LibraryService: ObservableObject {
    @Published var categories: [LibraryCategory] = []
    @Published var allParts: [LibraryPart] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let piecesFolderPath = "carParts/pieces"
    
    func loadLibrary() async {
        isLoading = true
        errorMessage = nil
        // Réinitialiser les données
        allParts = []
        categories = []
        
        do {
            // Charger depuis carparts.json
            try await loadFromJSON()
            
            // Vérifier que des pièces ont été chargées
            guard !allParts.isEmpty else {
                errorMessage = "Aucune pièce trouvée dans carparts.json"
                print("⚠️ Aucune pièce chargée")
                isLoading = false
                return
            }
            
            // Organiser par catégories
            organizeByCategories()
            
            // Vérifier que des catégories ont été créées
            guard !categories.isEmpty else {
                errorMessage = "Aucune catégorie trouvée. Vérifiez le format de carparts.json"
                print("⚠️ Aucune catégorie créée malgré \(allParts.count) pièces")
                isLoading = false
                return
            }
            
            print("✅ Bibliothèque chargée: \(allParts.count) pièces dans \(categories.count) catégories")
        } catch {
            // Extraire seulement le message principal sans les détails techniques
            let errorDesc = error.localizedDescription
            if errorDesc.contains("carparts.json introuvable") {
                errorMessage = "Erreur lors du chargement: carparts.json introuvable"
            } else {
                errorMessage = "Erreur lors du chargement: \(errorDesc)"
            }
            print("❌ Erreur LibraryService: \(error)")
        }
        
        isLoading = false
    }
    
    private func loadFromJSON() async throws {
        var jsonURL: URL?
        var triedPaths: [String] = []
        
        // Essayer plusieurs chemins possibles
        var possiblePaths: [(URL?, String)] = [
            // 1. Bundle avec subdirectory
            (Bundle.main.url(forResource: "carparts", withExtension: "json", subdirectory: "CarPartsFeature/Resources"), "Bundle: CarPartsFeature/Resources/carparts.json"),
            // 2. Bundle directement (sans subdirectory)
            (Bundle.main.url(forResource: "carparts", withExtension: "json"), "Bundle: carparts.json"),
            // 3. Documents/carparts.json
            (FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("carparts.json"), "Documents/carparts.json"),
            // 4. Documents/Admin/carparts.json
            (FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("Admin").appendingPathComponent("carparts.json"), "Documents/Admin/carparts.json")
        ]
        
        // 5. Essayer de trouver dans le projet (pour développement)
        if let projectPath = findProjectJSONPath() {
            possiblePaths.append((projectPath, "Projet: CarPartsFeature/Resources/carparts.json"))
        }
        
        // Trouver le premier chemin valide
        for (path, description) in possiblePaths {
            triedPaths.append(description)
            if let url = path {
                if FileManager.default.fileExists(atPath: url.path) {
                    jsonURL = url
                    print("✅ carparts.json trouvé à: \(description) (\(url.path))")
                    
                    // Si trouvé dans le projet mais pas dans Documents, copier vers Documents
                    if description.contains("Projet:") {
                        try? copyJSONToDocuments(from: url)
                    }
                    
                    break
                } else {
                    print("❌ Fichier non trouvé: \(description) (\(url.path))")
                }
            } else {
                print("❌ URL invalide: \(description)")
            }
        }
        
        guard let finalURL = jsonURL else {
            let errorMsg = "carparts.json introuvable. Chemins essayés:\n" + triedPaths.joined(separator: "\n")
            print("❌ \(errorMsg)")
            throw NSError(domain: "LibraryService", code: 1, userInfo: [NSLocalizedDescriptionKey: "carparts.json introuvable. Veuillez vérifier que le fichier est inclus dans le projet."])
        }
        
        let data = try Data(contentsOf: finalURL)
        print("📄 Fichier JSON lu: \(data.count) octets")
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            let parts = try decoder.decode([CarPartJSON].self, from: data)
            print("✅ \(parts.count) pièces décodées depuis carparts.json")
            
            allParts = parts.map { convertToLibraryPart($0) }
            print("✅ \(allParts.count) pièces converties en LibraryPart")
            
            // Afficher un échantillon des catégories trouvées
            let uniqueCategories = Set(allParts.map { $0.category })
            print("📂 Catégories uniques trouvées: \(uniqueCategories.joined(separator: ", "))")
        } catch {
            print("❌ Erreur de décodage JSON: \(error)")
            if let decodingError = error as? DecodingError {
                switch decodingError {
                case .keyNotFound(let key, let context):
                    print("   Clé manquante: \(key.stringValue) dans \(context.debugDescription)")
                case .typeMismatch(let type, let context):
                    print("   Type incorrect: \(type) dans \(context.debugDescription)")
                case .valueNotFound(let type, let context):
                    print("   Valeur manquante: \(type) dans \(context.debugDescription)")
                case .dataCorrupted(let context):
                    print("   Données corrompues: \(context.debugDescription)")
                @unknown default:
                    print("   Erreur de décodage inconnue")
                }
            }
            throw error
        }
    }
    
    private func findProjectJSONPath() -> URL? {
        // Essayer de trouver le fichier dans le projet
        let currentFile = URL(fileURLWithPath: #file)
        let projectRoot = currentFile
            .deletingLastPathComponent() // Services
            .deletingLastPathComponent() // mecaLens
        
        // Essayer plusieurs chemins possibles
        let possiblePaths = [
            projectRoot
                .appendingPathComponent("CarPartsFeature")
                .appendingPathComponent("Resources")
                .appendingPathComponent("carparts.json"),
            projectRoot
                .appendingPathComponent("carparts.json"),
            // Chemin absolu depuis le workspace
            URL(fileURLWithPath: "/Users/mac01l04/Downloads/mecaLens1 2/mecalens/CarPartsFeature/Resources/carparts.json")
        ]
        
        for path in possiblePaths {
            if FileManager.default.fileExists(atPath: path.path) {
                print("✅ Fichier trouvé dans le projet: \(path.path)")
                return path
            }
        }
        
        return nil
    }
    
    private func copyJSONToDocuments(from sourceURL: URL) {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let destinationURL = documentsPath.appendingPathComponent("carparts.json")
        
        do {
            // Créer le dossier Documents s'il n'existe pas
            try FileManager.default.createDirectory(at: documentsPath, withIntermediateDirectories: true)
            
            // Copier le fichier
            if FileManager.default.fileExists(atPath: destinationURL.path) {
                try FileManager.default.removeItem(at: destinationURL)
            }
            try FileManager.default.copyItem(at: sourceURL, to: destinationURL)
            print("✅ carparts.json copié vers Documents")
        } catch {
            print("⚠️ Impossible de copier carparts.json vers Documents: \(error.localizedDescription)")
        }
    }
    
    private func convertToLibraryPart(_ json: CarPartJSON) -> LibraryPart {
        LibraryPart(
            id: json.id,
            name: json.name,
            category: json.category,
            images: json.images,
            shortDescription: json.shortDescription,
            longDescription: json.longDescription,
            tags: json.tags
        )
    }
    
    private func organizeByCategories() {
        var categoriesDict: [String: [LibraryPart]] = [:]
        
        print("📦 Organisation de \(allParts.count) pièces en catégories...")
        
        for part in allParts {
            if categoriesDict[part.category] == nil {
                categoriesDict[part.category] = []
            }
            categoriesDict[part.category]?.append(part)
        }
        
        categories = categoriesDict.map { categoryName, parts in
            LibraryCategory(
                id: categoryName.lowercased().replacingOccurrences(of: " ", with: "-"),
                name: categoryName,
                icon: iconForCategory(categoryName),
                parts: parts.sorted { $0.name < $1.name }
            )
        }.sorted { $0.name < $1.name }
        
        print("✅ \(categories.count) catégories créées: \(categories.map { $0.name }.joined(separator: ", "))")
    }
    
    private func iconForCategory(_ category: String) -> String {
        let lowercased = category.lowercased()
        switch lowercased {
        case "moteur":
            return "engine.fill"
        case "système électrique", "systeme electrique":
            return "bolt.fill"
        case "refroidissement":
            return "thermometer"
        case "filtration", "filtres":
            return "drop.fill"
        case "suralimentation":
            return "wind"
        case "turbo":
            return "wind"
        case "radiateur":
            return "thermometer"
        case "pompe":
            return "drop.circle.fill"
        case "thermostat":
            return "thermometer.sun.fill"
        case "batterie":
            return "battery.100.bolt"
        case "ventilateur":
            return "fanblades.fill"
        default:
            return "wrench.and.screwdriver.fill"
        }
    }
    
    // MARK: - Add Part
    func addPart(_ part: LibraryPart) {
        // Ajouter la pièce à la liste
        allParts.append(part)
        
        // Réorganiser les catégories pour inclure la nouvelle pièce
        organizeByCategories()
        
        print("✅ Pièce ajoutée: \(part.name) dans la catégorie \(part.category)")
    }
    
    func getImageURL(for imagePath: String) -> URL? {
        // Normaliser le chemin (remplacer les backslashes par des slashes)
        let normalizedPath = imagePath.replacingOccurrences(of: "\\", with: "/")
        
        // Vérifier si c'est une image utilisateur (dans Documents/user_parts)
        if normalizedPath.hasPrefix("user_parts/") {
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let userImagePath = documentsPath.appendingPathComponent(normalizedPath)
            if FileManager.default.fileExists(atPath: userImagePath.path) {
                print("✅ Image utilisateur trouvée: \(normalizedPath)")
                return userImagePath
            }
        }
        
        // Essayer plusieurs stratégies de recherche
        
        // 1. Chercher dans le projet (pour développement) - PRIORITÉ
        let projectPath = URL(fileURLWithPath: #file)
            .deletingLastPathComponent() // Services
            .deletingLastPathComponent() // mecaLens
            .appendingPathComponent(piecesFolderPath)
            .appendingPathComponent(normalizedPath)
        if FileManager.default.fileExists(atPath: projectPath.path) {
            print("✅ Image trouvée (projet): \(normalizedPath)")
            return projectPath
        }
        
        // 2. Essayer avec le chemin absolu du workspace
        let workspacePath = URL(fileURLWithPath: "/Users/mac01l04/Downloads/mecaLens1 2/mecalens")
            .appendingPathComponent(piecesFolderPath)
            .appendingPathComponent(normalizedPath)
        if FileManager.default.fileExists(atPath: workspacePath.path) {
            print("✅ Image trouvée (workspace): \(normalizedPath)")
            return workspacePath
        }
        
        // 3. Chercher dans Documents
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fullPath = documentsPath.appendingPathComponent(piecesFolderPath).appendingPathComponent(normalizedPath)
        if FileManager.default.fileExists(atPath: fullPath.path) {
            print("✅ Image trouvée (Documents): \(normalizedPath)")
            return fullPath
        }
        
        // 4. Chercher dans le bundle avec le chemin complet
        if let bundleURL = Bundle.main.url(forResource: normalizedPath, withExtension: nil, subdirectory: piecesFolderPath) {
            print("✅ Image trouvée (bundle complet): \(normalizedPath)")
            return bundleURL
        }
        
        // 5. Chercher dans le bundle avec subdirectory (décomposer le chemin)
        let pathComponents = (normalizedPath as NSString).pathComponents
        if pathComponents.count > 1 {
            let fileName = pathComponents.last!
            let subdirectory = pathComponents.dropLast().joined(separator: "/")
            if let bundleURL = Bundle.main.url(forResource: fileName, 
                                             withExtension: nil, 
                                             subdirectory: "\(piecesFolderPath)/\(subdirectory)") {
                print("✅ Image trouvée (bundle subdirectory): \(normalizedPath)")
                return bundleURL
            }
        }
        
        // 6. Essayer avec juste le nom du fichier dans le bundle
        let fileName = (normalizedPath as NSString).lastPathComponent
        if let bundleURL = Bundle.main.url(forResource: fileName, withExtension: nil) {
            print("✅ Image trouvée (bundle nom seul): \(fileName)")
            return bundleURL
        }
        
        print("❌ Image non trouvée: \(normalizedPath)")
        return nil
    }
}

// MARK: - JSON Model
private struct CarPartJSON: Codable {
    let id: String
    let name: String
    let category: String
    let shortDescription: String
    let longDescription: String
    let tags: [String]
    let images: [String]
    let lastUpdated: Date?
}

