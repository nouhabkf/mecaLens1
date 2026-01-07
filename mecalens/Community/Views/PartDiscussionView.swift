//
//  PartDiscussionView.swift
//  mecaLens1
//
//  Vue des discussions contextuelles pour une pièce
//  Design professionnel et responsive
//

import SwiftUI

struct PartDiscussionView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    let partId: String
    let partName: String
    
    @StateObject private var discussionService = DiscussionService.shared
    @StateObject private var userManager = UserManager.shared
    @State private var showCreateQuestion = false
    @State private var selectedDiscussion: Discussion?
    
    var discussions: [Discussion] {
        discussionService.getDiscussions(for: partId)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background moderne
                theme.surfaceColor
                    .ignoresSafeArea()
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Header moderne avec badge
                        headerSection
                            .padding(.horizontal, 20)
                            .padding(.top, 16)
                            .padding(.bottom, 24)
                        
                        // Stats cards - Layout responsive
                        statsSection
                            .padding(.horizontal, 20)
                            .padding(.bottom, 24)
                        
                        // Bouton créer discussion - Toujours visible
                        createDiscussionButton
                            .padding(.horizontal, 20)
                            .padding(.bottom, 24)
                        
                        // Liste des discussions ou état vide
                        if discussions.isEmpty {
                            emptyStateSection
                                .padding(.horizontal, 20)
                                .padding(.top, 40)
                        } else {
                            discussionsListSection
                                .padding(.horizontal, 20)
                        }
                        
                        // Espacement final
                        Spacer()
                            .frame(height: 100)
                    }
                }
            }
            .navigationTitle("Discussions")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                                .imageScale(.medium)
                            Text("Retour")
                                .font(.system(size: 17))
                        }
                        .foregroundColor(theme.primaryColor)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCreateQuestion = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(theme.primaryColor)
                            .imageScale(.large)
                    }
                }
            }
            .sheet(isPresented: $showCreateQuestion) {
                CreateQuestionView(partId: partId, partName: partName)
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
            .sheet(item: $selectedDiscussion) { discussion in
                DiscussionDetailView(discussion: discussion)
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
            .onAppear {
                // Incrémenter les vues pour chaque discussion
                for discussion in discussions {
                    discussionService.incrementViewCount(for: discussion.id)
                }
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                // Icône avec badge
                ZStack {
                    Circle()
                        .fill(theme.primaryColor.opacity(0.15))
                        .frame(width: 56, height: 56)
                    
                    Image(systemName: "message.bubble.fill")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(theme.primaryColor)
                        .imageScale(.large)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Discussions")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Text(partName)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(theme.textSecondary)
                        .lineLimit(2)
                }
                
                Spacer()
            }
            
            Text("Posez des questions, partagez vos observations et expériences avec la communauté")
                .font(.system(size: 15))
                .foregroundColor(theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Stats Section
    private var statsSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                // Card Discussions
                StatCardCompact(
                    icon: "questionmark.circle.fill",
                    value: "\(discussions.count)",
                    label: "Discussions",
                    color: theme.primaryColor
                )
                
                // Card Résolues
                StatCardCompact(
                    icon: "checkmark.seal.fill",
                    value: "\(discussions.filter { $0.isResolved }.count)",
                    label: "Résolues",
                    color: .green
                )
                
                // Card Vues
                StatCardCompact(
                    icon: "eye.fill",
                    value: "\(discussions.reduce(0) { $0 + $1.viewCount })",
                    label: "Vues",
                    color: theme.textSecondary
                )
            }
        }
    }
    
    // MARK: - Create Discussion Button
    private var createDiscussionButton: some View {
        Button {
            showCreateQuestion = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .imageScale(.large)
                
                Text("Poser une question")
                    .font(.system(size: 17, weight: .semibold))
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .imageScale(.medium)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(theme.accentGradient)
            .cornerRadius(16)
            .shadow(color: theme.shadowColor.opacity(0.3), radius: 12, x: 0, y: 6)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Empty State Section
    private var emptyStateSection: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(theme.primaryColor.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "message.bubble")
                    .font(.system(size: 50, weight: .light))
                    .foregroundColor(theme.primaryColor.opacity(0.6))
                    .imageScale(.large)
            }
            
            VStack(spacing: 8) {
                Text("Aucune discussion")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                Text("Soyez le premier à poser une question ou partager une observation sur cette pièce")
                    .font(.system(size: 15))
                    .foregroundColor(theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Button {
                showCreateQuestion = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .imageScale(.medium)
                    Text("Créer la première discussion")
                        .font(.system(size: 17, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(theme.accentGradient)
                .cornerRadius(14)
                .shadow(color: theme.shadowColor.opacity(0.2), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
    
    // MARK: - Discussions List Section
    private var discussionsListSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Section title
            HStack {
                Text("Toutes les discussions")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                Spacer()
            }
            .padding(.bottom, 4)
            
            // Liste des discussions
            LazyVStack(spacing: 16) {
                ForEach(discussions) { discussion in
                    DiscussionCardModern(discussion: discussion)
                        .environmentObject(theme)
                        .onTapGesture {
                            selectedDiscussion = discussion
                        }
                }
            }
        }
    }
}

// MARK: - Stat Card Compact (Responsive)
struct StatCardCompact: View {
    @EnvironmentObject var theme: ThemeManager
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(color)
                    .imageScale(.medium)
            }
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(theme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(theme.cardColor)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(theme.borderColor.opacity(0.5), lineWidth: 1)
        )
        .shadow(color: theme.shadowColor.opacity(0.1), radius: 6, x: 0, y: 3)
    }
}

// MARK: - Discussion Card Modern (Design professionnel)
struct DiscussionCardModern: View {
    @EnvironmentObject var theme: ThemeManager
    let discussion: Discussion
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header avec auteur et badge
            HStack(alignment: .top, spacing: 12) {
                // Icône de catégorie
                ZStack {
                    Circle()
                        .fill(categoryBackgroundColor.opacity(0.15))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: discussion.category.icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(categoryColor)
                        .imageScale(.medium)
                }
                
                // Titre et métadonnées
                VStack(alignment: .leading, spacing: 6) {
                    Text(discussion.title)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    HStack(spacing: 6) {
                        Text(discussion.authorName)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(theme.textSecondary)
                        
                        Text("•")
                            .font(.system(size: 13))
                            .foregroundColor(theme.textSecondary)
                        
                        Text(formatDate(discussion.createdAt))
                            .font(.system(size: 13))
                            .foregroundColor(theme.textSecondary)
                    }
                }
                
                Spacer()
                
                // Badge résolu
                if discussion.isResolved {
                    VStack(spacing: 4) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.green)
                            .imageScale(.medium)
                        
                        Text("Résolu")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.green)
                    }
                }
            }
            .padding(16)
            
            // Contenu preview
            if !discussion.content.isEmpty {
                Text(discussion.content)
                    .font(.system(size: 15))
                    .foregroundColor(theme.textSecondary)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
            }
            
            Divider()
                .background(theme.borderColor.opacity(0.5))
                .padding(.horizontal, 16)
            
            // Footer avec stats
            HStack(spacing: 20) {
                // Réponses
                HStack(spacing: 6) {
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                        .imageScale(.small)
                    Text("\(discussion.answerCount)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(theme.textSecondary)
                }
                
                // Vues
                HStack(spacing: 6) {
                    Image(systemName: "eye.fill")
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                        .imageScale(.small)
                    Text("\(discussion.viewCount)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(theme.textSecondary)
                }
                
                Spacer()
                
                // Symptôme si présent
                if let symptom = discussion.symptomType {
                    HStack(spacing: 4) {
                        Image(systemName: symptom.icon)
                            .font(.system(size: 12))
                            .foregroundColor(theme.textSecondary)
                            .imageScale(.small)
                        Text(symptom.rawValue)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(theme.textSecondary)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(theme.surfaceColor)
                    .cornerRadius(8)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(theme.cardColor)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    discussion.isResolved ? Color.green.opacity(0.4) : theme.borderColor.opacity(0.5),
                    lineWidth: discussion.isResolved ? 1.5 : 1
                )
        )
        .shadow(color: theme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    private var categoryColor: Color {
        switch discussion.category {
        case .question:
            return theme.primaryColor
        case .observation:
            return .orange
        case .experience:
            return .blue
        case .verification:
            return .green
        }
    }
    
    private var categoryBackgroundColor: Color {
        categoryColor
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
