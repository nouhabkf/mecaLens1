//
//  LanguageSelectionView.swift
//  mecaLens1
//
//  Language Selection Interface
//

import SwiftUI

struct LanguageSelectionView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @State private var selectedLanguage: AppLanguage
    
    init() {
        _selectedLanguage = State(initialValue: LanguageManager.shared.currentLanguage)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        VStack(spacing: 12) {
                            Image(systemName: "globe")
                                .font(.system(size: 50, weight: .semibold))
                                .foregroundColor(theme.primaryColor)
                                .frame(width: 80, height: 80)
                                .background(theme.surfaceColor)
                                .clipShape(Circle())
                                .shadow(color: theme.shadowColor, radius: 10, x: 0, y: 5)
                            
                            Text(languageManager.localized("select_language"))
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                        }
                        .padding(.top, 30)
                        .padding(.bottom, 20)
                        
                        // Language Options
                        VStack(spacing: 15) {
                            ForEach(AppLanguage.allCases, id: \.self) { language in
                                LanguageOptionCard(
                                    language: language,
                                    isSelected: selectedLanguage == language,
                                    onSelect: {
                                        selectedLanguage = language
                                        languageManager.setLanguage(language)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(languageManager.localized("cancel")) {
                        dismiss()
                    }
                    .foregroundColor(theme.textPrimary)
                }
            }
        }
        .onAppear {
            selectedLanguage = languageManager.currentLanguage
        }
    }
}

// MARK: - Language Option Card
struct LanguageOptionCard: View {
    @EnvironmentObject var theme: ThemeManager
    let language: AppLanguage
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button {
            onSelect()
        } label: {
            HStack(spacing: 15) {
                // Flag
                Text(language.flag)
                    .font(.system(size: 40))
                
                // Language Name
                Text(language.rawValue)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                
                Spacer()
                
                // Checkmark if selected
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(theme.primaryColor)
                }
            }
            .padding(20)
            .background(theme.cardColor)
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(isSelected ? theme.primaryColor : theme.borderColor, lineWidth: isSelected ? 2 : 1)
            )
            .shadow(color: theme.shadowColor, radius: isSelected ? 8 : 5, x: 0, y: isSelected ? 4 : 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

