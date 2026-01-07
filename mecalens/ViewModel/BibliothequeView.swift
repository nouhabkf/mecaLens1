//
//  BibliothequeView.swift
//  mecaLens1
//
//  Bibliothèque complète avec catégories, pièces, photos et fiches
//

import SwiftUI
import Foundation

// Import FavoritesStore depuis CarPartsFeature
// FavoritesStore est défini dans CarPartsFeature/Stores/FavoritesStore.swift

struct BibliothequeView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Binding var selectedTab: DashboardView.TabItem
    @StateObject private var libraryService = LibraryService()
    @StateObject private var aiService = AIRecommendationService()
    @ObservedObject private var recentPartsStore = RecentPartsStore.shared
    @StateObject private var favoritesStore = FavoritesStore()
    @State private var searchText = ""
    @State private var selectedCategory: LibraryCategory?
    @State private var selectedCategoryFilter: LibraryCategory? // Filtre actif (peut être différent de selectedCategory)
    @State private var selectedPart: LibraryPart?
    @State private var showPartDetail = false
    @State private var showEducationalSheet = false
    @State private var sortOption: SortOption = .name
    @State private var showAddContent = false
    
    enum SortOption: String, CaseIterable {
        case name = "Nom"
        case category = "Catégorie"
        case recent = "Plus récent"
        case oldest = "Plus ancien"
    }
    
    private var filteredCategories: [LibraryCategory] {
        var categories = libraryService.categories
        
        // Filtrer par recherche textuelle
        if !searchText.isEmpty {
            categories = categories.filter { category in
                category.name.localizedCaseInsensitiveContains(searchText) ||
                category.parts.contains { $0.name.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        // Filtrer par catégorie sélectionnée (si un filtre est actif)
        if let filterCategory = selectedCategoryFilter {
            categories = categories.filter { $0.id == filterCategory.id }
        }
        
        return categories
    }
    
    private var filteredParts: [LibraryPart] {
        // Si on est dans une catégorie spécifique, filtrer les pièces de cette catégorie
        if let category = selectedCategory {
            var parts = category.parts
            
            // Appliquer le filtre de recherche textuelle
            if !searchText.isEmpty {
                parts = parts.filter { part in
                    part.name.localizedCaseInsensitiveContains(searchText) ||
                    part.shortDescription.localizedCaseInsensitiveContains(searchText) ||
                    part.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
                }
            }
            
            // Appliquer le tri
            return sortedParts(parts)
        }
        
        // Si on est dans la vue des catégories, retourner toutes les pièces filtrées
        if selectedCategory == nil {
            var allParts = libraryService.allParts
            
            // Filtrer par recherche textuelle
            if !searchText.isEmpty {
                allParts = allParts.filter { part in
                    part.name.localizedCaseInsensitiveContains(searchText) ||
                    part.shortDescription.localizedCaseInsensitiveContains(searchText) ||
                    part.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
                }
            }
            
            // Filtrer par catégorie si un filtre est actif
            if let filterCategory = selectedCategoryFilter {
                allParts = allParts.filter { $0.category == filterCategory.name }
            }
            
            return sortedParts(allParts)
        }
        
        return []
    }
    
    private func sortedParts(_ parts: [LibraryPart]) -> [LibraryPart] {
        switch sortOption {
        case .name:
            return parts.sorted { $0.name < $1.name }
        case .category:
            return parts.sorted { $0.category < $1.category }
        case .recent:
            // Pour l'instant, on trie par nom (on pourrait ajouter une date de création)
            return parts.sorted { $0.name < $1.name }
        case .oldest:
            return parts.sorted { $0.name > $1.name }
        }
    }
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Barre de recherche et filtre
                searchAndFilterView
                
                // Contenu principal
                if libraryService.isLoading {
                    loadingView
                } else if let error = libraryService.errorMessage {
                    errorView(error)
                } else if libraryService.categories.isEmpty && libraryService.allParts.isEmpty {
                    // Aucune donnée chargée
                    VStack(spacing: 20) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 50))
                            .foregroundColor(theme.warningColor)
                        Text(languageManager.localized("aucune_donnee"))
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(theme.textPrimary)
                        Button(languageManager.localized("reessayer")) {
                            Task {
                                await libraryService.loadLibrary()
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(theme.accentGradient)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if selectedCategory == nil {
                    categoriesView
                } else {
                    partsGridView
                }
            }
        }
        .task {
            await libraryService.loadLibrary()
        }
        .sheet(isPresented: $showPartDetail) {
            if let part = selectedPart {
                PartDetailSheetView(part: part, libraryService: libraryService)
                    .environmentObject(theme)
            }
        }
        .sheet(isPresented: $showEducationalSheet) {
            if let part = selectedPart {
                AIEducationalSheetView(part: Part(name: part.name, icon: iconForPart(part.name), date: "", category: part.category))
                    .environmentObject(theme)
            }
        }
        .sheet(isPresented: $showAddContent) {
            AddPartView(libraryService: libraryService)
                .environmentObject(theme)
                .environmentObject(languageManager)
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            if selectedCategory != nil {
                Button {
                    withAnimation {
                        selectedCategory = nil
                        searchText = ""
                    }
                } label: {
                    Image(systemName: "arrow.left.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(theme.textPrimary)
                        .shadow(color: theme.shadowColor, radius: 3)
                }
            } else {
                Button {
                    withAnimation {
                        selectedTab = .home
                    }
                } label: {
                    Image(systemName: "arrow.left.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(theme.textPrimary)
                        .shadow(color: theme.shadowColor, radius: 3)
                }
            }
            
            Spacer()
            
            Text(selectedCategory?.name ?? languageManager.localized("bibliotheque"))
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(theme.textPrimary)
                .shadow(color: theme.shadowColor, radius: 2)
            
            Spacer()
            
            Button {
                showAddContent = true
            } label: {
                Image(systemName: "plus.circle.fill")
                .font(.system(size: 28))
                    .foregroundColor(theme.primaryColor)
                    .shadow(color: theme.shadowColor, radius: 3)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 10)
    }
    
    // MARK: - Add Content Section
    private var addContentSection: some View {
        Button {
            showAddContent = true
        } label: {
            HStack(spacing: 15) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [theme.primaryColor.opacity(0.2), theme.accentColor.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [theme.primaryColor, theme.accentColor],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(languageManager.localized("add_content"))
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Text(languageManager.localized("add_content_hint"))
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textSecondary)
            }
            .padding(16)
            .background(theme.cardColor)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [theme.primaryColor.opacity(0.3), theme.accentColor.opacity(0.3)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: theme.shadowColor.opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(ScaleButtonStyle())
        .sheet(isPresented: $showAddContent) {
            AddContentView()
                .environmentObject(theme)
                .environmentObject(languageManager)
        }
    }
    
    // MARK: - Sort Filter Section
    private var sortFilterSection: some View {
        HStack(spacing: 12) {
            Image(systemName: "line.3.horizontal.decrease.circle.fill")
                .font(.system(size: 18))
                .foregroundColor(theme.primaryColor)
            
            Text(languageManager.localized("sort_by"))
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            Spacer()
            
            Menu {
                ForEach(SortOption.allCases, id: \.self) { option in
                    Button {
                        withAnimation {
                            sortOption = option
                        }
                    } label: {
                        HStack {
                            Text(languageManager.localized("sort_\(option.rawValue.lowercased().replacingOccurrences(of: " ", with: "_"))"))
                            if sortOption == option {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(languageManager.localized("sort_\(sortOption.rawValue.lowercased().replacingOccurrences(of: " ", with: "_"))"))
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(theme.primaryColor)
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(theme.primaryColor)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(theme.primaryColor.opacity(0.1))
                .cornerRadius(10)
            }
        }
        .padding(12)
        .background(theme.cardColor)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(theme.borderColor, lineWidth: 1)
        )
    }
    
    // MARK: - Search and Filter
    private var searchAndFilterView: some View {
        VStack(spacing: 12) {
            // Barre de recherche
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(theme.textSecondary)
                    .padding(.leading, 16)
                
                TextField(languageManager.localized("rechercher_piece"), text: $searchText)
                    .foregroundColor(theme.textPrimary)
                    .font(.system(size: 16))
                
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(theme.textSecondary)
                    }
                    .padding(.trailing, 12)
                }
            }
            .frame(height: 50)
            .background(theme.surfaceColor)
            .cornerRadius(15)
            .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
            
            // Filtres par catégorie (si on est dans les catégories)
            if selectedCategory == nil && !libraryService.categories.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Filtrer par catégorie")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        
                        Spacer()
                        
                        if selectedCategoryFilter != nil {
                            Button {
                                withAnimation {
                                    selectedCategoryFilter = nil
                                }
                            } label: {
                                Text("Réinitialiser")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(theme.primaryColor)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            // Bouton "Toutes"
                            Button {
                                withAnimation {
                                    selectedCategoryFilter = nil
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "square.grid.2x2")
                                        .font(.system(size: 12))
                                        .imageScale(.small)
                                    Text("Toutes")
                                        .font(.system(size: 14, weight: .medium))
                                }
                                .foregroundColor(selectedCategoryFilter == nil ? .white : theme.textPrimary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    Group {
                                        if selectedCategoryFilter == nil {
                                            theme.accentGradient
                                        } else {
                                            theme.cardColor
                                        }
                                    }
                                )
                                .cornerRadius(20)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(theme.borderColor, lineWidth: selectedCategoryFilter == nil ? 0 : 1)
                                )
                            }
                            
                            // Boutons de catégories
                            ForEach(libraryService.categories) { category in
                                CategoryFilterButton(
                                    category: category,
                                    isSelected: selectedCategoryFilter?.id == category.id,
                                    action: {
                                        withAnimation {
                                            if selectedCategoryFilter?.id == category.id {
                                                selectedCategoryFilter = nil
                                            } else {
                                                selectedCategoryFilter = category
                                            }
                                        }
                                    }
                                )
                                .environmentObject(theme)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 15)
    }
    
    // MARK: - Categories View
    private var categoriesView: some View {
        Group {
            if filteredCategories.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "folder.badge.questionmark")
                        .font(.system(size: 50))
                        .foregroundColor(theme.textSecondary)
                    Text(languageManager.localized("aucune_categorie"))
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(theme.textPrimary)
                    Text("\(libraryService.allParts.count) \(languageManager.localized("pieces_chargees"))")
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, 100)
            } else {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 15),
                GridItem(.flexible(), spacing: 15)
            ], spacing: 15) {
                ForEach(filteredCategories) { category in
                    CategoryCard(category: category) {
                        withAnimation {
                            selectedCategory = category
                        }
                    }
                    .environmentObject(theme)
                    .environmentObject(languageManager)
                }
            }
            .padding(20)
            .padding(.bottom, 100)
                }
            }
        }
    }
    
    // MARK: - Parts Grid View
    private var partsGridView: some View {
        ScrollView {
            if filteredParts.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 50))
                        .foregroundColor(theme.textSecondary)
                    Text(languageManager.localized("aucune_piece"))
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(theme.textPrimary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, 100)
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        // Section "Plus" pour ajouter du contenu
                        if selectedCategory == nil {
                            addContentSection
                                .padding(.horizontal, 20)
                                .padding(.top, 10)
                        }
                        
                        // Filtres de tri (si on est dans une catégorie ou si on a des pièces filtrées)
                        if selectedCategory != nil || (!filteredParts.isEmpty && selectedCategory == nil) {
                            sortFilterSection
                                .padding(.horizontal, 20)
                        }
                        
                        // Liste des pièces en format vertical
                        if !filteredParts.isEmpty {
                            LazyVStack(spacing: 16) {
                                ForEach(filteredParts) { part in
                                PartListCard(
                                    part: part,
                                    libraryService: libraryService,
                                    favoritesStore: favoritesStore,
                                    isFavorite: favoritesStore.isFavorite(id: part.id)
                                ) {
                                    // Enregistrer dans les pièces récentes
                                    recentPartsStore.addPart(
                                        id: part.id,
                                        name: part.name,
                                        category: part.category,
                                        imageURLs: part.images,
                                        description: part.shortDescription,
                                        tags: part.tags
                                    )
                            selectedPart = part
                            showPartDetail = true
                        } onEducationalTap: {
                            selectedPart = part
                            showEducationalSheet = true
                                } onFavoriteTap: {
                                    favoritesStore.toggle(id: part.id)
                                }
                                .environmentObject(theme)
                            }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 100)
                        } else {
                            // État vide avec message
                            VStack(spacing: 20) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 50))
                                    .foregroundColor(theme.textSecondary)
                                    .imageScale(.large)
                                
                                Text(languageManager.localized("aucune_piece"))
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(theme.textPrimary)
                                
                                if !searchText.isEmpty || selectedCategoryFilter != nil {
                                    Text("Aucune pièce ne correspond à vos critères de recherche")
                                        .font(.system(size: 14))
                                        .foregroundColor(theme.textSecondary)
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal, 40)
                                    
                                    Button {
                                        withAnimation {
                                            searchText = ""
                                            selectedCategoryFilter = nil
                                        }
                                    } label: {
                                        Text("Réinitialiser les filtres")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(theme.primaryColor)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 8)
                                            .background(theme.primaryColor.opacity(0.1))
                                            .cornerRadius(8)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 100)
                            .padding(.bottom, 100)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: theme.textPrimary))
                .scaleEffect(1.5)
            Text(languageManager.localized("chargement"))
                .font(.system(size: 16))
                .foregroundColor(theme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Error View
    private func errorView(_ error: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(theme.warningColor)
            Text(error)
                .font(.system(size: 16))
                .foregroundColor(theme.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button("Réessayer") {
                Task {
                    await libraryService.loadLibrary()
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(theme.accentGradient)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func iconForPart(_ name: String) -> String {
        let lower = name.lowercased()
        if lower.contains("alternateur") { return "bolt.circle.fill" }
        if lower.contains("radiateur") { return "thermometer" }
        if lower.contains("batterie") { return "battery.100.bolt" }
        if lower.contains("turbo") { return "wind" }
        if lower.contains("démarreur") { return "power" }
        return "wrench.and.screwdriver.fill"
    }
}

// MARK: - Category Card
struct CategoryCard: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    let category: LibraryCategory
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(theme.accentGradient)
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: category.icon)
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(.white)
                }
                .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 3)
                
                Text(category.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                HStack(spacing: 4) {
                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 10))
                    Text("\(category.partsCount) \(languageManager.localized("pieces"))")
                        .font(.system(size: 12))
                }
                .foregroundColor(theme.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .padding(.horizontal, 12)
            .background(theme.cardColor)
            .cornerRadius(18)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(theme.borderColor, lineWidth: 1)
            )
            .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Category Filter Button
struct CategoryFilterButton: View {
    @EnvironmentObject var theme: ThemeManager
    let category: LibraryCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.system(size: 12))
                Text(category.name)
                    .font(.system(size: 14, weight: .medium))
            }
            .foregroundColor(isSelected ? .white : theme.textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Group {
                    if isSelected {
                        theme.accentGradient
                    } else {
                        theme.cardColor
                    }
                }
            )
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(theme.borderColor, lineWidth: 1)
            )
        }
    }
}

// MARK: - Part Card
struct PartCard: View {
    @EnvironmentObject var theme: ThemeManager
    let part: LibraryPart
    let libraryService: LibraryService
    let onTap: () -> Void
    let onEducationalTap: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Image
            ZStack(alignment: .topTrailing) {
                if let imagePath = part.primaryImage,
                   let imageURL = libraryService.getImageURL(for: imagePath) {
                    Group {
                        if imageURL.isFileURL {
                            // Pour les fichiers locaux, charger directement
                            if let uiImage = UIImage(contentsOfFile: imageURL.path) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                placeholderImage
                            }
                        } else {
                            // Pour les URLs HTTP/HTTPS, utiliser AsyncImage
                    AsyncImage(url: imageURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .failure, .empty:
                            placeholderImage
                        @unknown default:
                            placeholderImage
                                }
                            }
                        }
                    }
                    .frame(height: 140)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    placeholderImage
                }
            }
            
            // Info
            VStack(alignment: .leading, spacing: 6) {
                Text(part.name)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                    .lineLimit(2)
                
                Text(part.category)
                    .font(.system(size: 13))
                    .foregroundColor(theme.textSecondary)
                
                if !part.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(part.tags.prefix(2), id: \.self) { tag in
                                Text(tag)
                                    .font(.system(size: 10))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(theme.primaryColor.opacity(0.2))
                                    .foregroundColor(theme.primaryColor)
                                    .cornerRadius(6)
                            }
                        }
                    }
                }
            }
        }
        .padding(12)
        .background(theme.cardColor)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(theme.borderColor, lineWidth: 1)
        )
        .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
        .onTapGesture {
            onTap()
        }
    }
    
    private var placeholderImage: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(theme.surfaceColor)
            .frame(height: 140)
            .overlay {
                Image(systemName: "photo")
                    .font(.system(size: 40))
                    .foregroundColor(theme.textSecondary)
            }
    }
}

// MARK: - Part Detail Sheet
struct PartDetailSheetView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    let part: LibraryPart
    let libraryService: LibraryService
    @State private var currentImageIndex = 0
    @State private var showDiscussions = false
    @State private var showShareCard = false
    @StateObject private var discussionService = DiscussionService.shared
    @StateObject private var garageService = UserGarageService.shared
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Carousel d'images
                        if !part.images.isEmpty {
                            TabView(selection: $currentImageIndex) {
                                ForEach(Array(part.images.enumerated()), id: \.offset) { index, imagePath in
                                    if let imageURL = libraryService.getImageURL(for: imagePath) {
                                        Group {
                                            if imageURL.isFileURL {
                                                // Pour les fichiers locaux, charger directement
                                                if let uiImage = UIImage(contentsOfFile: imageURL.path) {
                                                    Image(uiImage: uiImage)
                                                        .resizable()
                                                        .scaledToFill()
                                                } else {
                                                    placeholderImage
                                                }
                                            } else {
                                                // Pour les URLs HTTP/HTTPS, utiliser AsyncImage
                                        AsyncImage(url: imageURL) { phase in
                                            switch phase {
                                            case .success(let image):
                                                image
                                                    .resizable()
                                                    .scaledToFill()
                                            case .failure, .empty:
                                                placeholderImage
                                            @unknown default:
                                                placeholderImage
                                                    }
                                                }
                                            }
                                        }
                                        .frame(height: 300)
                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                        .tag(index)
                                    }
                                }
                            }
                            .frame(height: 320)
                            .tabViewStyle(.page(indexDisplayMode: .never))
                            
                            // Indicateurs de page
                            if part.images.count > 1 {
                                HStack(spacing: 6) {
                                    ForEach(0..<part.images.count, id: \.self) { index in
                                        Circle()
                                            .fill(index == currentImageIndex ? Color.white : Color.white.opacity(0.4))
                                            .frame(width: 8, height: 8)
                                    }
                                }
                                .padding(.top, -30)
                            }
                        }
                        
                        // Titre et catégorie
                        VStack(alignment: .leading, spacing: 6) {
                            Text(part.name)
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                            
                            Text(part.category)
                                .font(.system(size: 16))
                                .foregroundColor(theme.textSecondary)
                        }
                        .padding(.horizontal, 20)
                        
                        // Description courte
                        Text(part.shortDescription)
                            .font(.system(size: 16))
                            .foregroundColor(theme.textPrimary)
                            .padding(.horizontal, 20)
                        
                        // Tags
                        if !part.tags.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(part.tags, id: \.self) { tag in
                                        Text(tag)
                                            .font(.system(size: 12))
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(theme.primaryColor.opacity(0.2))
                                            .foregroundColor(theme.primaryColor)
                                            .cornerRadius(8)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        
                        // Description détaillée
                        if !part.longDescription.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(languageManager.localized("fiche_technique"))
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(theme.textPrimary)
                                
                                Text(part.longDescription)
                                    .font(.system(size: 15))
                                    .foregroundColor(theme.textSecondary)
                                    .lineSpacing(4)
                            }
                            .padding(20)
                            .background(theme.cardColor)
                            .cornerRadius(16)
                            .padding(.horizontal, 20)
                        }
                        
                        // Discussions Section (inclut les actions)
                        discussionsSection
                    }
                    .padding(.vertical, 10)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button {
                            showShareCard = true
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundColor(theme.primaryColor)
                        }
                        
                        Button(languageManager.localized("fermer")) {
                            dismiss()
                        }
                        .foregroundColor(theme.primaryColor)
                    }
                }
            }
            .fullScreenCover(isPresented: $showDiscussions) {
                PartDiscussionView(partId: part.id, partName: part.name)
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
            .sheet(isPresented: $showShareCard) {
                NavigationStack {
                    PartShareCard(part: part)
                        .environmentObject(theme)
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .navigationBarTrailing) {
                                Button("Fermer") {
                                    showShareCard = false
                                }
                                .foregroundColor(theme.primaryColor)
                            }
                        }
                }
            }
            .onAppear {
                // Ajouter la pièce au garage (étudiée)
                let garagePart = GaragePart(
                    partId: part.id,
                    partName: part.name,
                    system: part.category,
                    source: .studied
                )
                garageService.addStudiedPart(garagePart)
            }
        }
    }
    
    // MARK: - Discussions Section
    private var discussionsSection: some View {
        let discussions = discussionService.getDiscussions(for: part.id)
        let resolvedCount = discussions.filter { $0.isResolved }.count
        
        return VStack(alignment: .leading, spacing: 16) {
            // Section header
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Discussions")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    if !discussions.isEmpty {
                        HStack(spacing: 8) {
                            Text("\(discussions.count) discussion\(discussions.count > 1 ? "s" : "")")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(theme.textSecondary)
                            
                            if resolvedCount > 0 {
                                Text("•")
                                    .foregroundColor(theme.textSecondary)
                                
                                HStack(spacing: 4) {
                                    Image(systemName: "checkmark.seal.fill")
                                        .font(.system(size: 12))
                                        .foregroundColor(.green)
                                        .imageScale(.small)
                                    Text("\(resolvedCount) résolue\(resolvedCount > 1 ? "s" : "")")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.green)
                                }
                            }
                        }
                    }
                }
                
                Spacer()
                
                if !discussions.isEmpty {
                    ZStack {
                        Circle()
                            .fill(theme.primaryColor.opacity(0.15))
                            .frame(width: 44, height: 44)
                        
                        Text("\(discussions.count)")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(theme.primaryColor)
                    }
                }
            }
            .padding(.horizontal, 20)
            
            // Bouton Voir les discussions
            if !discussions.isEmpty {
                Button {
                    showDiscussions = true
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.2))
                                .frame(width: 40, height: 40)
                            
                            Image(systemName: "message.bubble.fill")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .imageScale(.medium)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Voir les discussions")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Text("\(discussions.count) discussion\(discussions.count > 1 ? "s" : "") disponible\(discussions.count > 1 ? "s" : "")")
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .imageScale(.medium)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity)
                    .background(theme.accentGradient)
                    .cornerRadius(16)
                    .shadow(color: theme.shadowColor.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal, 20)
            }
            
            // Bouton Poser une question
            Button {
                showDiscussions = true
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(theme.primaryColor.opacity(0.15))
                            .frame(width: 40, height: 40)
                        
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(theme.primaryColor)
                            .imageScale(.medium)
                    }
                    
                    Text("Poser une question")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(theme.textPrimary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(theme.textSecondary)
                        .imageScale(.medium)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity)
                .background(theme.cardColor)
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(theme.borderColor.opacity(0.5), lineWidth: 1.5)
                )
                .shadow(color: theme.shadowColor.opacity(0.1), radius: 6, x: 0, y: 3)
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(theme.surfaceColor)
        )
        .padding(.horizontal, 20)
    }
    
    // MARK: - Actions Section (removed - merged into discussionsSection)
    private var actionsSection: some View {
        EmptyView()
    }
    
    private var placeholderImage: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(theme.surfaceColor)
            .frame(height: 300)
            .overlay {
                Image(systemName: "photo")
                    .font(.system(size: 50))
                    .foregroundColor(theme.textSecondary)
            }
    }
}

// MARK: - Part List Card (Format verticale)
struct PartListCard: View {
    @EnvironmentObject var theme: ThemeManager
    let part: LibraryPart
    let libraryService: LibraryService
    let favoritesStore: FavoritesStore
    let isFavorite: Bool
    let onTap: () -> Void
    let onEducationalTap: () -> Void
    let onFavoriteTap: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // Image à gauche
            ZStack(alignment: .topTrailing) {
                if let imagePath = part.primaryImage,
                   let imageURL = libraryService.getImageURL(for: imagePath) {
                    Group {
                        if imageURL.isFileURL {
                            if let uiImage = UIImage(contentsOfFile: imageURL.path) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                placeholderImage
                            }
                        } else {
                            AsyncImage(url: imageURL) { phase in
                                switch phase {
                                case .success(let image):
                                    image
                                        .resizable()
                                        .scaledToFill()
                                case .failure, .empty:
                                    placeholderImage
                                @unknown default:
                                    placeholderImage
                                }
                            }
                        }
                    }
                    .frame(width: 100, height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    placeholderImage
                        .frame(width: 100, height: 100)
                }
            }
            
            // Contenu à droite
            VStack(alignment: .leading, spacing: 8) {
                // Titre et bouton favoris
                HStack(alignment: .top, spacing: 8) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(part.name)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                            .lineLimit(2)
                        
                        Text(part.category)
                            .font(.system(size: 13))
                            .foregroundColor(theme.textSecondary)
                    }
                    
                    Spacer()
                    
                    // Bouton cœur pour favoris
                    Button(action: onFavoriteTap) {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(isFavorite ? .red : theme.textSecondary)
                            .animation(.spring(response: 0.3), value: isFavorite)
                    }
                    .buttonStyle(.plain)
                }
                
                // Description
                if !part.shortDescription.isEmpty {
                    Text(part.shortDescription)
                        .font(.system(size: 13))
                        .foregroundColor(theme.textSecondary)
                        .lineLimit(2)
                }
                
                // Tags
                if !part.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(part.tags.prefix(3), id: \.self) { tag in
                                Text(tag)
                                    .font(.system(size: 10, weight: .medium))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(theme.primaryColor.opacity(0.15))
                                    .foregroundColor(theme.primaryColor)
                                    .cornerRadius(6)
                            }
                        }
                    }
                }
            }
            
            Spacer()
        }
        .padding(16)
        .background(theme.cardColor)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(theme.borderColor, lineWidth: 1)
        )
        .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
        .onTapGesture {
            onTap()
        }
    }
    
    private var placeholderImage: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        colors: [Color.gray.opacity(0.2), Color.gray.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Image(systemName: "photo")
                .font(.system(size: 24))
                .foregroundColor(.gray.opacity(0.4))
            }
    }
}
