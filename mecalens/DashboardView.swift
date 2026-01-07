//
//  DashboardView.swift
//  mecaLens1
//
//  Created by mac01L04 on 12/11/2025.
//

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var notifStore: NotificationsStore
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject private var searchService = GlobalSearchService()
    @State private var searchText = ""
    @State private var showMenu = false
    @State private var selectedTab: TabItem = .home
    @State private var showChatbot = false
    @State private var showScanner = false
    @State private var showProfile = false
    @State private var showFavorites = false
    @State private var showHistory = false
    @State private var showStatistics = false
    @State private var showHelp = false
    @State private var showAbout = false
    @State private var showAllParts = false
    @State private var showAllQuizzes = false
    @State private var showNotifications = false
    @State private var showNotificationPopover = false
    @State private var showSearchResults = false
    @State private var selectedQuiz: Quiz?
    @State private var showQuizView = false
    @State private var showFilteredParts = false
    @State private var selectedPartName: String = ""
    @State private var selectedPartCategory: String? = nil
    @State private var showMaintenance = false
    @State private var showFaultSimulator = false
    @State private var showCommunity = false
    @State private var showMechanicalSystem = false
    @State private var showMaps = false
    
    enum TabItem {
        case home, biblio, settings
    }
    
    // Propriétés calculées pour la recherche
    private var filteredRecentParts: [Part] {
        if searchText.isEmpty {
            return recentParts
        } else {
            return recentParts.filter { part in
                part.name.localizedCaseInsensitiveContains(searchText) ||
                part.category?.localizedCaseInsensitiveContains(searchText) ?? false
            }
        }
    }
    
    private var filteredRecommendedParts: [Part] {
        if searchText.isEmpty {
            return recommendedParts
        } else {
            return recommendedParts.filter { part in
                part.name.localizedCaseInsensitiveContains(searchText) ||
                part.category?.localizedCaseInsensitiveContains(searchText) ?? false
            }
        }
    }
    
    private var filteredQuizzes: [Quiz] {
        if searchText.isEmpty {
            return quizzes
        } else {
            return quizzes.filter { quiz in
                quiz.title.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        Group {
            if selectedTab == .settings {
                SettingsView(selectedTab: $selectedTab)
                    .environmentObject(theme)
            } else if selectedTab == .biblio {
                BibliothequeView(selectedTab: $selectedTab)
                    .environmentObject(theme)
            } else {
                dashboardContent()
            }
        }
        .fullScreenCover(isPresented: $showScanner) {
            ScannerView()
        }
        .fullScreenCover(isPresented: $showProfile) {
            ProfileView(showMenu: $showMenu)
                .environmentObject(theme)
        }
        .fullScreenCover(isPresented: $showFavorites) {
            FavoritesView(showMenu: $showMenu)
                .environmentObject(theme)
        }
        .fullScreenCover(isPresented: $showHistory) {
            HistoryView(showMenu: $showMenu)
                .environmentObject(theme)
        }
        .fullScreenCover(isPresented: $showStatistics) {
            StatisticsView(showMenu: $showMenu)
                .environmentObject(theme)
        }
        .fullScreenCover(isPresented: $showHelp) {
            HelpView(showMenu: $showMenu)
                .environmentObject(theme)
        }
        .fullScreenCover(isPresented: $showAbout) {
            AboutView(showMenu: $showMenu)
                .environmentObject(theme)
        }
        .fullScreenCover(isPresented: $showChatbot) {
            ChatbotView(showChatbot: $showChatbot)
                .environmentObject(theme)
        }
        .fullScreenCover(isPresented: $showAllParts) {
            AllPartsView()
                .environmentObject(theme)
        }
        .fullScreenCover(isPresented: $showAllQuizzes) {
            AllQuizzesView()
                .environmentObject(theme)
        }
        // Notifications sheet
        .sheet(isPresented: $showNotifications) {
            NotificationsView()
                .environmentObject(notifStore)
                .environmentObject(theme)
        }
        // Search Results sheet
        .sheet(isPresented: $showSearchResults) {
            SearchResultsView(searchService: searchService) { result in
                handleSearchResultTap(result)
            }
            .environmentObject(theme)
        }
        // Quiz View
        .fullScreenCover(isPresented: $showQuizView) {
            if let quiz = selectedQuiz {
                QuizView(quizTopic: quiz.title, quizIcon: quiz.icon, numberOfQuestions: quiz.questionsCount)
                    .environmentObject(theme)
            }
        }
        // Filtered Parts View
        .sheet(isPresented: $showFilteredParts) {
            FilteredPartsView(partName: selectedPartName, partCategory: selectedPartCategory, selectedTab: $selectedTab)
                .environmentObject(theme)
        }
        // Maps View
        .fullScreenCover(isPresented: $showMaps) {
            MapsMainView()
                .environmentObject(theme)
        }
        // Maintenance View
        .fullScreenCover(isPresented: $showMaintenance) {
            NavigationStack {
                MaintenanceHomeView()
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
        }
        // Fault Simulator View
        .fullScreenCover(isPresented: $showFaultSimulator) {
            NavigationStack {
                FaultSimulatorView()
                    .environmentObject(theme)
            }
        }
        // Community View
        .fullScreenCover(isPresented: $showCommunity) {
            NavigationStack {
                CommunityMainView()
                    .environmentObject(theme)
            }
        }
        // Mechanical System View
        .fullScreenCover(isPresented: $showMechanicalSystem) {
            MechanicalSystemView()
                .environmentObject(theme)
        }
    }
    
    // MARK: - Search Result Handler
    private func handleSearchResultTap(_ result: SearchResult) {
        showSearchResults = false
        
        switch result.type {
        case .quiz:
            if let quiz = result.quiz {
                selectedQuiz = quiz
                showQuizView = true
            }
        case .carPart:
            if let carPartId = result.carPartId {
                // Naviguer vers la bibliothèque et ouvrir la pièce
                selectedTab = .biblio
                // Vous pouvez ajouter une logique pour ouvrir directement la pièce
            }
        case .part:
            // Naviguer vers la bibliothèque
            selectedTab = .biblio
        case .category:
            selectedTab = .biblio
        }
    }
    
    @ViewBuilder
    private func dashboardContent() -> some View {
        ZStack {
            // Background gradient
            theme.primaryGradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // ScrollView pour le contenu principal
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Header: menu + notification action
                        HStack(spacing: 12) {
                            Button {
                                withAnimation(.spring(response: 0.3)) {
                                    self.showMenu.toggle()
                                }
                            } label: {
                                Image(systemName: "line.3.horizontal")
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                    .frame(width: 44, height: 44)
                                    .background(theme.surfaceColor.opacity(0.8))
                                    .cornerRadius(12)
                                    .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
                            }
                            .buttonStyle(ScaleButtonStyle())
                            
                            Spacer()
                            
                            Button {
                                withAnimation(.spring(response: 0.3)) {
                                    showNotificationPopover.toggle()
                                }
                            } label: {
                                ZStack(alignment: .topTrailing) {
                                    Image(systemName: "bell.badge.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(theme.textPrimary)
                                    if notifStore.unreadCount() > 0 {
                                        Text("\(notifStore.unreadCount())")
                                            .font(.caption2).bold()
                                            .foregroundColor(.white)
                                            .padding(5)
                                            .background(Color.red)
                                            .clipShape(Circle())
                                            .offset(x: 10, y: -10)
                                    }
                                }
                                .padding(10)
                                .background(theme.surfaceColor.opacity(0.9))
                                .cornerRadius(14)
                                .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
                            }
                            .accessibilityLabel("Notifications")
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        
                        // Barre de recherche centrée
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(theme.textSecondary)
                                .padding(.leading, 12)
                            
                            TextField("Rechercher (moteur, quiz, pièces...)", text: $searchText)
                                .foregroundColor(theme.textPrimary)
                                .font(.system(size: 15))
                                .textInputAutocapitalization(.never)
                                .disableAutocorrection(true)
                                .onChange(of: searchText) { oldValue, newValue in
                                    if !newValue.isEmpty {
                                        searchService.search(query: newValue)
                                        if !searchService.searchResults.isEmpty {
                                            showSearchResults = true
                                        }
                                    } else {
                                        searchService.clearSearch()
                                        showSearchResults = false
                                    }
                                }
                                .onSubmit {
                                    if !searchText.isEmpty {
                                        searchService.search(query: searchText)
                                        showSearchResults = true
                                    }
                                }
                            
                            if !searchText.isEmpty {
                                Button {
                                    searchText = ""
                                    searchService.clearSearch()
                                    showSearchResults = false
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(theme.textSecondary)
                                }
                                .padding(.trailing, 8)
                            }
                        }
                        .frame(height: 46)
                        .background(theme.surfaceColor)
                        .cornerRadius(14)
                        .shadow(color: theme.shadowColor, radius: 6, x: 0, y: 2)
                        .padding(.horizontal, 20)
                        .onTapGesture {
                            if !searchText.isEmpty && !searchService.searchResults.isEmpty {
                                showSearchResults = true
                            }
                        }
                        
                        // News carousel under search
                        NewsCarouselView()
                            .environmentObject(notifStore)
                            .padding(.top, 12)
                        
                        // Boutons d'action rapide
                        VStack(spacing: 10) {
                            // Première ligne - 2 boutons
                            HStack(spacing: 10) {
                                // Bouton Scanner
                                Button {
                                    self.showScanner = true
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(.white)
                                        
                                        Text("Scanner")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(theme.accentGradient)
                                    .cornerRadius(15)
                                    .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                                }
                                .buttonStyle(ScaleButtonStyle())
                                
                                // Bouton Maps
                                Button {
                                    self.showMaps = true
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: "map.fill")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(.white)
                                        
                                        Text("Maps")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(
                                        LinearGradient(
                                            colors: [Color.blue.opacity(0.8), Color.cyan.opacity(0.9)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .cornerRadius(15)
                                    .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                                }
                                .buttonStyle(ScaleButtonStyle())
                            }
                            
                            // Deuxième ligne - 2 boutons
                            HStack(spacing: 10) {
                                // Carnet d'entretien
                                Button {
                                    self.showMaintenance = true
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: "wrench.and.screwdriver.fill")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(.white)
                                        
                                        Text("Carnet d'entretien")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(
                                        LinearGradient(
                                            colors: [theme.primaryColor, theme.accentColor],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .cornerRadius(15)
                                    .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                                }
                                .buttonStyle(ScaleButtonStyle())
                                
                                // Simulateur de pannes
                                Button {
                                    self.showFaultSimulator = true
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: "exclamationmark.triangle.fill")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(.white)
                                        
                                        Text("Simulateur pannes")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(
                                        LinearGradient(
                                            colors: [theme.primaryColor, theme.primaryDark],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .cornerRadius(15)
                                    .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                                }
                                .buttonStyle(ScaleButtonStyle())
                            }
                            
                            // Troisième ligne - 2 boutons
                            HStack(spacing: 10) {
                                // Communauté
                                Button {
                                    self.showCommunity = true
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: "person.3.fill")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(.white)
                                        
                                        Text("Communauté")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(
                                        LinearGradient(
                                            colors: [Color.purple.opacity(0.8), Color.pink.opacity(0.9)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .cornerRadius(15)
                                    .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                                }
                                .buttonStyle(ScaleButtonStyle())
                                
                                // Système Mécanique
                                Button {
                                    self.showMechanicalSystem = true
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: "gearshape.2.fill")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(.white)
                                        
                                        Text("Système Mécanique")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(
                                        LinearGradient(
                                            colors: [Color.indigo.opacity(0.8), Color.blue.opacity(0.9)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .cornerRadius(15)
                                    .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                                }
                                .buttonStyle(ScaleButtonStyle())
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Pièces récemment étudiées
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Text(searchText.isEmpty ? "Pièces récemment étudiées" : "Résultats de recherche")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(theme.textPrimary)
                                
                                Spacer()
                                
                                if searchText.isEmpty {
                                    Button {
                                        showAllParts = true
                                    } label: {
                                        Text("Voir tout")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(theme.primaryColor)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            
                            if !filteredRecentParts.isEmpty {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 15) {
                                        ForEach(filteredRecentParts, id: \.id) { part in
                                            RecentPartCard(part: part) {
                                                selectedPartName = part.name
                                                selectedPartCategory = part.category
                                                showFilteredParts = true
                                            }
                                            .environmentObject(theme)
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                }
                            } else if !searchText.isEmpty {
                                VStack(spacing: 10) {
                                    Image(systemName: "magnifyingglass")
                                        .font(.system(size: 40))
                                        .foregroundColor(theme.textSecondary)
                                    Text("Aucun résultat trouvé pour \"\(searchText)\"")
                                        .font(.system(size: 16))
                                        .foregroundColor(theme.textSecondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 40)
                            }
                        }
                        .padding(.top, 10)
                        
                        // Recommandé pour toi (AI)
                        if searchText.isEmpty || !filteredRecommendedParts.isEmpty {
                            VStack(alignment: .leading, spacing: 15) {
                                if !filteredRecommendedParts.isEmpty {
                                    HStack {
                                        Image(systemName: "sparkles")
                                            .foregroundColor(theme.warningColor)
                                            .font(.system(size: 20))
                                        
                                        Text("Recommandé pour toi")
                                            .font(.system(size: 20, weight: .bold))
                                            .foregroundColor(theme.textPrimary)
                                    }
                                    .padding(.horizontal, 20)
                                    
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 15) {
                                            ForEach(filteredRecommendedParts, id: \.id) { part in
                                                RecommendedPartCard(part: part) {
                                                    selectedPartName = part.name
                                                    selectedPartCategory = part.category
                                                    showFilteredParts = true
                                                }
                                                .environmentObject(theme)
                                            }
                                        }
                                        .padding(.horizontal, 20)
                                    }
                                }
                            }
                            .padding(.top, 10)
                        }
                        
                        // Quizz
                        if searchText.isEmpty || !filteredQuizzes.isEmpty {
                            VStack(alignment: .leading, spacing: 15) {
                                if !filteredQuizzes.isEmpty {
                                    HStack {
                                        Text("Quizz")
                                            .font(.system(size: 20, weight: .bold))
                                            .foregroundColor(theme.textPrimary)
                                        
                                        Spacer()
                                        
                                        if searchText.isEmpty {
                                            Button {
                                                showAllQuizzes = true
                                            } label: {
                                                Text("Voir tout")
                                                    .font(.system(size: 14, weight: .semibold))
                                                    .foregroundColor(theme.primaryColor)
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                    
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 15) {
                                            ForEach(filteredQuizzes, id: \.id) { quiz in
                                                QuizCard(quiz: quiz)
                                                    .environmentObject(theme)
                                            }
                                        }
                                        .padding(.horizontal, 20)
                                    }
                                }
                            }
                            .padding(.top, 10)
                        }
                    }
                    .padding(.top, 10)
                    .padding(.bottom, 100) // Espace pour le menu du bas
                }
                
                Spacer()
            }
            
            // Popover notifications
            if showNotificationPopover {
                Color.black.opacity(0.001)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3)) {
                            showNotificationPopover = false
                        }
                    }
                    .zIndex(1)
                
                NotificationPopoverView(
                    notifications: Array(notifStore.notifications.prefix(5)),
                    open: { note in
                        openNotification(note)
                        withAnimation(.spring(response: 0.3)) {
                            showNotificationPopover = false
                        }
                    },
                    markAllRead: {
                        notifStore.markAllRead()
                    },
                    showAll: {
                        showNotificationPopover = false
                        showNotifications = true
                    }
                )
                .environmentObject(theme)
                .frame(width: 320)
                .padding(.top, 70)
                .padding(.trailing, 16)
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(2)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            }
            
            // Menu latéral
            if showMenu {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3)) {
                            self.showMenu = false
                        }
                    }
                
                SideMenuView(
                    showMenu: $showMenu,
                    showProfile: $showProfile,
                    showFavorites: $showFavorites,
                    showHistory: $showHistory,
                    showStatistics: $showStatistics,
                    showHelp: $showHelp,
                    showAbout: $showAbout
                )
                    .environmentObject(theme)
                    .environmentObject(notifStore)
                    .transition(.move(edge: .leading))
            }
            
            // Bouton flottant du chatbot et menu du bas
            VStack(spacing: 0) {
                Spacer()
                
                // Bouton chatbot flottant - positionné à droite
                HStack {
                    Spacer()
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            showChatbot = true
                        }
                    } label: {
                        ZStack {
                            // Cercle externe avec effet de brillance
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            theme.primaryColor.opacity(0.2),
                                            theme.accentColor.opacity(0.15)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 70, height: 70)
                                .blur(radius: 4)
                            
                            // Cercle principal avec gradient amélioré
                            Circle()
                                .fill(theme.accentGradient)
                                .frame(width: 64, height: 64)
                                .overlay(
                                    Circle()
                                        .stroke(
                                            LinearGradient(
                                                colors: [
                                                    Color.white.opacity(0.3),
                                                    Color.clear
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 2
                                        )
                                )
                                .shadow(color: theme.primaryColor.opacity(0.5), radius: 15, x: 0, y: 8)
                                .shadow(color: theme.shadowColor.opacity(0.3), radius: 8, x: 0, y: 4)
                            
                            // Icône du chatbot
                            Image(systemName: "message.circle.fill")
                                .font(.system(size: 30, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.white, Color.white.opacity(0.9)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .padding(.trailing, 20) // Espacement depuis le bord droit
                }
                .padding(.bottom, 12) // Espacement entre le bouton et la barre de navigation
                
                // Menu du bas
                BottomMenuView(selectedTab: $selectedTab, showChatbot: $showChatbot)
                    .environmentObject(theme)
                    .background(
                        ZStack {
                            theme.surfaceColor.opacity(0.95)
                            theme.surfaceColor.opacity(0.1)
                        }
                        .background(.ultraThinMaterial)
                    )
                    .cornerRadius(20, corners: [.topLeft, .topRight])
                    .shadow(color: theme.shadowColor, radius: 10, x: 0, y: -5)
            }
        }
    }
}

// MARK: - Recent Part Card
struct RecentPartCard: View {
    @EnvironmentObject var theme: ThemeManager
    let part: Part
    var onTap: (() -> Void)? = nil
    
    var body: some View {
        Button {
            onTap?()
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                // Image de la pièce
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(theme.accentGradient.opacity(0.3))
                        .frame(width: 140, height: 100)
                    
                    Image(systemName: part.icon)
                        .font(.system(size: 40))
                        .foregroundColor(theme.primaryColor)
                }
                
                // Nom de la pièce
                Text(part.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                // Date
                Text(part.date)
                    .font(.system(size: 12))
                    .foregroundColor(theme.textSecondary)
            }
            .frame(width: 140)
            .padding(12)
            .background(theme.cardColor)
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(theme.borderColor, lineWidth: 1)
            )
            .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Helpers
extension DashboardView {
    private func openNotification(_ note: NotificationsStore.Note) {
        if let link = note.url, let url = URL(string: link) {
            UIApplication.shared.open(url)
        }
        notifStore.markRead(note.id)
    }
}
