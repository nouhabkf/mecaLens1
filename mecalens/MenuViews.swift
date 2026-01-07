//
//  MenuViews.swift
//  mecaLens1
//
//  Views for Menu Items (Favorites, History, Statistics, Help, About)
//

import SwiftUI

// MARK: - Favorites View
struct FavoritesView: View {
    @EnvironmentObject var theme: ThemeManager
    @ObservedObject private var languageManager = LanguageManager.shared
    @Binding var showMenu: Bool
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            VStack {
                // Header
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(theme.textPrimary)
                    }
                    
                    Spacer()
                    
                    Text(languageManager.localized("favorites"))
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.left.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.clear)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 20)
                
                // Content
                VStack(spacing: 20) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 60))
                        .foregroundColor(theme.primaryColor)
                        .padding(.top, 100)
                    
                    Text(languageManager.localized("no_favorites"))
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(theme.textSecondary)
                }
                
                Spacer()
            }
        }
    }
}

// MARK: - History View
struct HistoryView: View {
    @EnvironmentObject var theme: ThemeManager
    @ObservedObject private var languageManager = LanguageManager.shared
    @ObservedObject private var historyManager = QuizHistoryManager.shared
    @Binding var showMenu: Bool
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            VStack {
                // Header
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(theme.textPrimary)
                    }
                    
                    Spacer()
                    
                    Text(languageManager.localized("history"))
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.left.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.clear)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 20)
                
                // Content
                ScrollView {
                    if historyManager.historyItems.isEmpty {
                        VStack(spacing: 20) {
                            Image(systemName: "clock.fill")
                                .font(.system(size: 60))
                                .foregroundColor(theme.primaryColor)
                                .padding(.top, 100)
                            
                            Text(languageManager.localized("no_history"))
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(theme.textSecondary)
                        }
                    } else {
                        LazyVStack(spacing: 15) {
                            ForEach(historyManager.historyItems) { item in
                                QuizHistoryCard(item: item)
                                    .environmentObject(theme)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 15)
                    }
                }
                .onAppear {
                    // Refresh history when view appears
                    historyManager.loadHistory()
                }
            }
        }
    }
}

// MARK: - Statistics View
struct StatisticsView: View {
    @EnvironmentObject var theme: ThemeManager
    @ObservedObject private var languageManager = LanguageManager.shared
    @Binding var showMenu: Bool
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "arrow.left.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(theme.textPrimary)
                        }
                        
                        Spacer()
                        
                        Text(languageManager.localized("statistics"))
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        
                        Spacer()
                        
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.clear)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                    
                    // Stats Cards
                    VStack(spacing: 20) {
                        StatCard(
                            icon: "doc.text.fill",
                            title: "Pièces étudiées",
                            value: "0",
                            color: theme.primaryColor
                        )
                        
                        StatCard(
                            icon: "camera.fill",
                            title: "Scans effectués",
                            value: "0",
                            color: theme.accentColor
                        )
                        
                        StatCard(
                            icon: "star.fill",
                            title: "Favoris",
                            value: "0",
                            color: theme.warningColor
                        )
                        
                        StatCard(
                            icon: "checkmark.circle.fill",
                            title: "Quizz complétés",
                            value: "0",
                            color: theme.successColor
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    @EnvironmentObject var theme: ThemeManager
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Image(systemName: icon)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(theme.textSecondary)
                
                Text(value)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(theme.textPrimary)
            }
            
            Spacer()
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(15)
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(theme.borderColor, lineWidth: 1)
        )
        .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
    }
}

// MARK: - Help View
struct HelpView: View {
    @EnvironmentObject var theme: ThemeManager
    @ObservedObject private var languageManager = LanguageManager.shared
    @Binding var showMenu: Bool
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "arrow.left.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(theme.textPrimary)
                        }
                        
                        Spacer()
                        
                        Text(languageManager.localized("help"))
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        
                        Spacer()
                        
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.clear)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                    
                    // Help Content
                    VStack(alignment: .leading, spacing: 20) {
                        HelpSection(
                            icon: "camera.fill",
                            title: "Comment scanner une pièce?",
                            content: "Utilisez le bouton Scanner sur l'écran d'accueil pour prendre une photo d'une pièce mécanique. L'application analysera automatiquement la pièce."
                        )
                        
                        HelpSection(
                            icon: "books.vertical.fill",
                            title: "Utiliser la bibliothèque",
                            content: "Accédez à la bibliothèque pour voir toutes les catégories de pièces. Vous pouvez créer de nouvelles catégories et rechercher des pièces."
                        )
                        
                        HelpSection(
                            icon: "moon.fill",
                            title: "Mode sombre",
                            content: "Activez le mode sombre dans les paramètres pour une meilleure expérience visuelle, surtout dans des conditions de faible luminosité."
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
    }
}

// MARK: - Help Section
struct HelpSection: View {
    @EnvironmentObject var theme: ThemeManager
    let icon: String
    let title: String
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(theme.primaryColor)
                    .frame(width: 40)
                
                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(theme.textPrimary)
            }
            
            Text(content)
                .font(.system(size: 15))
                .foregroundColor(theme.textSecondary)
                .padding(.leading, 52)
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(15)
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(theme.borderColor, lineWidth: 1)
        )
        .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
    }
}

// MARK: - About View
struct AboutView: View {
    @EnvironmentObject var theme: ThemeManager
    @ObservedObject private var languageManager = LanguageManager.shared
    @Binding var showMenu: Bool
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "arrow.left.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(theme.textPrimary)
                        }
                        
                        Spacer()
                        
                        Text(languageManager.localized("about"))
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        
                        Spacer()
                        
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.clear)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                    
                    // App Logo
                    Image("Logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .shadow(color: theme.shadowColor, radius: 15, x: 0, y: 8)
                        .padding(.top, 20)
                    
                    // App Info
                    VStack(spacing: 15) {
                        Text("MECAVISION")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        
                        Text("Version 1.0.0")
                            .font(.system(size: 16))
                            .foregroundColor(theme.textSecondary)
                        
                        Text("Application professionnelle pour l'identification et l'étude de pièces mécaniques.")
                            .font(.system(size: 15))
                            .foregroundColor(theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                    }
                    .padding(.bottom, 30)
                }
            }
        }
    }
}

