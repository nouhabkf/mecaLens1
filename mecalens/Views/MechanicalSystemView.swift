//
//  MechanicalSystemView.swift
//  mecaLens1
//
//  Vue principale du Système Mécanique avec menu des 3 sections
//

import SwiftUI

struct MechanicalSystemView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedSection: SectionType? = nil
    
    enum SectionType {
        case games2D
        case adventure
        case laboratory
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        headerView
                            .padding(.top, 20)
                        
                        // Description
                        descriptionView
                            .padding(.horizontal, 20)
                        
                        // Menu des 3 sections
                        sectionsMenu
                            .padding(.horizontal, 20)
                            .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Système Mécanique")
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
            }
            .fullScreenCover(item: Binding(
                get: { selectedSection },
                set: { selectedSection = $0 }
            )) { section in
                switch section {
                case .games2D:
                    Games2DView()
                        .environmentObject(theme)
                        .environmentObject(languageManager)
                case .adventure:
                    MechanicalAdventureView()
                        .environmentObject(theme)
                        .environmentObject(languageManager)
                case .laboratory:
                    MechanicalLaboratoryView()
                        .environmentObject(theme)
                        .environmentObject(languageManager)
                }
            }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [theme.primaryColor.opacity(0.3), theme.accentColor.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Image(systemName: "gearshape.2.fill")
                    .font(.system(size: 60, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [theme.primaryColor, theme.accentColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            Text("Système Mécanique")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(theme.textPrimary)
        }
    }
    
    // MARK: - Description
    private var descriptionView: some View {
        Text("Explorez la mécanique automobile de manière interactive et éducative")
            .font(.system(size: 16))
            .foregroundColor(theme.textSecondary)
            .multilineTextAlignment(.center)
            .padding(.vertical, 8)
    }
    
    // MARK: - Sections Menu
    private var sectionsMenu: some View {
        VStack(spacing: 20) {
            // Section 1: Jeux 2D mécaniques
            SectionCard(
                icon: "gamecontroller.fill",
                title: "Jeux 2D mécaniques",
                description: "Apprenez les bases de la mécanique de manière ludique avec des jeux éducatifs interactifs",
                gradientColors: [Color.blue, Color.cyan],
                action: {
                    selectedSection = .games2D
                }
            )
            .environmentObject(theme)
            
            // Section 2: Aventure Mécanique
            SectionCard(
                icon: "book.fill",
                title: "Aventure Mécanique",
                description: "Cours et vidéos pédagogiques pour maîtriser tous les aspects de la mécanique automobile",
                gradientColors: [Color.purple, Color.pink],
                action: {
                    selectedSection = .adventure
                }
            )
            .environmentObject(theme)
            
            // Section 3: Laboratoire
            SectionCard(
                icon: "flask.fill",
                title: "Laboratoire",
                description: "Simulations et outils pratiques pour expérimenter et tester vos connaissances",
                gradientColors: [Color.orange, Color.red],
                action: {
                    selectedSection = .laboratory
                }
            )
            .environmentObject(theme)
        }
    }
}

// MARK: - Section Card
struct SectionCard: View {
    @EnvironmentObject var theme: ThemeManager
    
    let icon: String
    let title: String
    let description: String
    let gradientColors: [Color]
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                // Icône
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: gradientColors.map { $0.opacity(0.2) },
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 70, height: 70)
                    
                    Image(systemName: icon)
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: gradientColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                
                // Contenu
                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Text(description)
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(theme.textSecondary)
            }
            .padding(20)
            .background(theme.cardColor)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            colors: gradientColors.map { $0.opacity(0.3) },
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 2
                    )
            )
            .shadow(color: theme.shadowColor.opacity(0.2), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Extension pour SectionType
extension MechanicalSystemView.SectionType: Identifiable {
    var id: Self { self }
}

