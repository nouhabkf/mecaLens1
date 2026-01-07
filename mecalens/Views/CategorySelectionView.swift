//
//  CategorySelectionView.swift
//  mecaLens1
//
//  Vue pour sélectionner une catégorie existante ou créer une nouvelle catégorie
//

import SwiftUI

struct CategorySelectionView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @ObservedObject var libraryService: LibraryService
    @Binding var selectedCategory: String?
    @Binding var showAddPartForm: Bool
    
    @State private var showNewCategorySheet = false
    @State private var newCategoryName = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.surfaceColor
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        headerSection
                            .padding(.top, 20)
                        
                        // Liste des catégories existantes
                        if !libraryService.categories.isEmpty {
                            categoriesListSection
                        } else {
                            emptyCategoriesSection
                        }
                        
                        // Bouton pour créer une nouvelle catégorie
                        newCategoryButton
                            .padding(.horizontal, 20)
                            .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Sélectionner une catégorie")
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
            }
            .sheet(isPresented: $showNewCategorySheet) {
                newCategorySheet
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [theme.primaryColor.opacity(0.2), theme.accentColor.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                
                Image(systemName: "folder.badge.plus")
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [theme.primaryColor, theme.accentColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .imageScale(.large)
            }
            
            Text("Choisissez une catégorie")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            Text("Sélectionnez une catégorie existante ou créez-en une nouvelle")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Categories List Section
    private var categoriesListSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Catégories existantes")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                
                Spacer()
                
                Text("\(libraryService.categories.count)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textSecondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(theme.primaryColor.opacity(0.1))
                    .cornerRadius(8)
            }
            .padding(.horizontal, 20)
            
            LazyVStack(spacing: 12) {
                ForEach(libraryService.categories) { category in
                    CategorySelectionCard(
                        category: category,
                        action: {
                            selectedCategory = category.name
                            showAddPartForm = true
                        }
                    )
                    .environmentObject(theme)
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - Empty Categories Section
    private var emptyCategoriesSection: some View {
        VStack(spacing: 20) {
            Image(systemName: "folder.badge.questionmark")
                .font(.system(size: 60))
                .foregroundColor(theme.textSecondary)
                .imageScale(.large)
            
            Text("Aucune catégorie disponible")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            Text("Créez votre première catégorie pour commencer")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(.vertical, 40)
    }
    
    // MARK: - New Category Button
    private var newCategoryButton: some View {
        Button {
            showNewCategorySheet = true
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                        .imageScale(.medium)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Ajouter une nouvelle catégorie")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("Créer une catégorie personnalisée")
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
    }
    
    // MARK: - New Category Sheet
    private var newCategorySheet: some View {
        NavigationStack {
            ZStack {
                theme.surfaceColor
                    .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [theme.primaryColor.opacity(0.2), theme.accentColor.opacity(0.2)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 70, height: 70)
                            
                            Image(systemName: "folder.badge.plus")
                                .font(.system(size: 32, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [theme.primaryColor, theme.accentColor],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .imageScale(.large)
                        }
                        
                        Text("Nouvelle catégorie")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        
                        Text("Donnez un nom à votre nouvelle catégorie")
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    .padding(.top, 20)
                    
                    // Champ de saisie
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Nom de la catégorie *")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        
                        TextField("Ex: Système électrique", text: $newCategoryName)
                            .padding(14)
                            .background(theme.cardColor)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(theme.borderColor, lineWidth: 1)
                            )
                            .foregroundColor(theme.textPrimary)
                            .autocapitalization(.words)
                    }
                    .padding(.horizontal, 20)
                    
                    // Bouton de validation
                    Button {
                        if !newCategoryName.trimmingCharacters(in: .whitespaces).isEmpty {
                            selectedCategory = newCategoryName.trimmingCharacters(in: .whitespaces)
                            showNewCategorySheet = false
                            showAddPartForm = true
                        }
                    } label: {
                        HStack {
                            Text("Créer et continuer")
                                .font(.system(size: 16, weight: .semibold))
                            
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 18))
                                .imageScale(.medium)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background {
                            if !newCategoryName.trimmingCharacters(in: .whitespaces).isEmpty {
                                theme.accentGradient
                            } else {
                                Color.gray.opacity(0.5)
                            }
                        }
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    .disabled(newCategoryName.trimmingCharacters(in: .whitespaces).isEmpty)
                    
                    Spacer()
                }
            }
            .navigationTitle("Nouvelle catégorie")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showNewCategorySheet = false
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(theme.textSecondary)
                            .imageScale(.medium)
                    }
                }
            }
        }
    }
}

// MARK: - Category Selection Card
struct CategorySelectionCard: View {
    @EnvironmentObject var theme: ThemeManager
    let category: LibraryCategory
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Icône de catégorie
                ZStack {
                    Circle()
                        .fill(theme.primaryColor.opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: category.icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(theme.primaryColor)
                        .imageScale(.medium)
                }
                
                // Informations
                VStack(alignment: .leading, spacing: 4) {
                    Text(category.name)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(theme.textPrimary)
                    
                    HStack(spacing: 6) {
                        Image(systemName: "doc.text.fill")
                            .font(.system(size: 11))
                            .foregroundColor(theme.textSecondary)
                            .imageScale(.small)
                        
                        Text("\(category.partsCount) pièce\(category.partsCount > 1 ? "s" : "")")
                            .font(.system(size: 13))
                            .foregroundColor(theme.textSecondary)
                    }
                }
                
                Spacer()
                
                // Chevron
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textSecondary)
                    .imageScale(.medium)
            }
            .padding(16)
            .background(theme.cardColor)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(theme.borderColor.opacity(0.5), lineWidth: 1.5)
            )
            .shadow(color: theme.shadowColor.opacity(0.1), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

