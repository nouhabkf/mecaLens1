//
//  CommunityFeedView.swift
//  mecaLens1
//
//  Vue principale du feed communautaire style Facebook/Twitter
//

import SwiftUI

struct CommunityFeedView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @StateObject private var discussionService = DiscussionService.shared
    @StateObject private var userManager = UserManager.shared
    
    @State private var showCreatePost = false
    @State private var selectedDiscussion: Discussion?
    @State private var selectedFilter: FeedFilter = .all
    @State private var searchText = ""
    @State private var showShareSheet = false
    @State private var shareContent: String = ""
    
    enum FeedFilter: String, CaseIterable {
        case all = "Tout"
        case following = "Abonnements"
        case trending = "Tendances"
        case questions = "Questions"
    }
    
    var allDiscussions: [Discussion] {
        discussionService.discussions
            .sorted { $0.createdAt > $1.createdAt }
    }
    
    var filteredDiscussions: [Discussion] {
        var discussions = allDiscussions
        
        // Filtre par type
        switch selectedFilter {
        case .all:
            break
        case .following:
            // TODO: Implémenter le système de suivi
            break
        case .trending:
            discussions = discussions.sorted { ($0.likeCount + $0.answerCount) > ($1.likeCount + $1.answerCount) }
        case .questions:
            discussions = discussions.filter { $0.category == .question }
        }
        
        // Filtre par recherche
        if !searchText.isEmpty {
            discussions = discussions.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.content.localizedCaseInsensitiveContains(searchText) ||
                $0.authorName.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return discussions
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search Bar
                    searchBar
                    
                    // Filter Tabs
                    filterTabs
                    
                    // Feed
                    if filteredDiscussions.isEmpty {
                        emptyFeedView
                    } else {
                        feedContent
                    }
                }
            }
            .navigationTitle("Communauté")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.backward")
                            .foregroundColor(theme.primaryColor)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCreatePost = true
                    } label: {
                        Image(systemName: "square.and.pencil")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(theme.primaryColor)
                    }
                }
            }
            .sheet(isPresented: $showCreatePost) {
                NavigationStack {
                    CreatePostView()
                        .environmentObject(theme)
                        .environmentObject(languageManager)
                }
            }
            .sheet(item: $selectedDiscussion) { discussion in
                NavigationStack {
                    DiscussionDetailView(discussion: discussion)
                        .environmentObject(theme)
                        .environmentObject(languageManager)
                }
            }
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(items: [shareContent])
            }
        }
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(theme.textSecondary)
            
            TextField("Rechercher dans la communauté...", text: $searchText)
                .foregroundColor(theme.textPrimary)
            
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(theme.textSecondary)
                }
            }
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
    
    // MARK: - Filter Tabs
    private var filterTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(FeedFilter.allCases, id: \.self) { filter in
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            selectedFilter = filter
                        }
                    } label: {
                        Text(filter.rawValue)
                            .font(.system(size: 15, weight: selectedFilter == filter ? .semibold : .regular))
                            .foregroundColor(selectedFilter == filter ? .white : theme.textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(selectedFilter == filter ? theme.primaryColor : Color(.systemGray6))
                            .cornerRadius(20)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.bottom, 8)
    }
    
    // MARK: - Feed Content
    private var feedContent: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredDiscussions.indices, id: \.self) { index in
                    PostCard(
                        discussionService: discussionService,
                        discussion: $discussionService.discussions[index],
                        onTap: {
                            selectedDiscussion = discussionService.discussions[index]
                        },
                        onComment: {
                            selectedDiscussion = discussionService.discussions[index]
                        },
                        onShare: {
                            let discussion = discussionService.discussions[index]
                            shareContent = "\(discussion.title)\n\n\(discussion.content)"
                            showShareSheet = true
                        }
                    )
                    .environmentObject(theme)
                    .padding(.horizontal, 16)
                }
            }
            .padding(.vertical, 12)
        }
        .refreshable {
            // Refresh feed
            discussionService.loadData()
        }
    }
    
    // MARK: - Empty Feed View
    private var emptyFeedView: some View {
        VStack(spacing: 20) {
            Image(systemName: "message.fill")
                .font(.system(size: 60))
                .foregroundColor(theme.textSecondary.opacity(0.5))
            
            Text(searchText.isEmpty ? "Aucune publication" : "Aucun résultat")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            Text(searchText.isEmpty ?
                 "Soyez le premier à partager quelque chose avec la communauté" :
                 "Aucune publication ne correspond à votre recherche")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            if searchText.isEmpty {
                Button {
                    showCreatePost = true
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Créer une publication")
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(theme.accentGradient)
                    .cornerRadius(12)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 60)
    }
}


