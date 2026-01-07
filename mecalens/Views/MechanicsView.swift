//
//  MechanicsView.swift
//  mecaLens1
//
//  Vue avec 2 options : Appeler ou Aller vers mécanicien
//

import SwiftUI

struct MechanicsView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    @State private var showCallList = false
    @State private var showMap = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Header Icon
                    VStack(spacing: 12) {
                        Image(systemName: "wrench.and.screwdriver.fill")
                            .font(.system(size: 60, weight: .semibold))
                            .foregroundColor(theme.primaryColor)
                            .frame(width: 100, height: 100)
                            .background(
                                Circle()
                                    .fill(theme.surfaceColor)
                                    .shadow(color: theme.shadowColor, radius: 15, x: 0, y: 8)
                            )
                        
                        Text(languageManager.localized("mechanics"))
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        
                        Text(languageManager.localized("choose_option"))
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                    }
                    .padding(.top, 40)
                    
                    // Two Options
                    VStack(spacing: 20) {
                        // Option 1: Call
                        MechanicsOptionButton(
                            icon: "phone.fill",
                            title: languageManager.localized("call_mechanic"),
                            subtitle: languageManager.localized("see_numbers"),
                            gradient: LinearGradient(
                                colors: [Color.green.opacity(0.8), Color.teal.opacity(0.9)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            action: {
                                showCallList = true
                            }
                        )
                        .environmentObject(theme)
                        
                        // Option 2: Go to
                        MechanicsOptionButton(
                            icon: "map.fill",
                            title: languageManager.localized("go_to_mechanic"),
                            subtitle: languageManager.localized("see_on_map"),
                            gradient: LinearGradient(
                                colors: [theme.primaryColor.opacity(0.8), theme.accentColor.opacity(0.9)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            action: {
                                showMap = true
                            }
                        )
                        .environmentObject(theme)
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(languageManager.localized("fermer")) {
                        dismiss()
                    }
                    .foregroundColor(theme.primaryColor)
                }
            }
        }
        .sheet(isPresented: $showCallList) {
            MechanicsCallListView()
                .environmentObject(theme)
                .environmentObject(languageManager)
        }
        .sheet(isPresented: $showMap) {
            MechanicsMapView()
                .environmentObject(theme)
                .environmentObject(languageManager)
        }
    }
}

// MARK: - Mechanics Option Button
struct MechanicsOptionButton: View {
    @EnvironmentObject var theme: ThemeManager
    let icon: String
    let title: String
    let subtitle: String
    let gradient: LinearGradient
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                // Icon
                ZStack {
                    Circle()
                        .fill(gradient)
                        .frame(width: 70, height: 70)
                        .shadow(color: theme.shadowColor, radius: 10, x: 0, y: 5)
                    
                    Image(systemName: icon)
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(.white)
                }
                
                // Text
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                }
                
                Spacer()
                
                // Arrow
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(theme.textSecondary)
            }
            .padding(20)
            .background(theme.cardColor)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(theme.borderColor, lineWidth: 1)
            )
            .shadow(color: theme.shadowColor, radius: 12, x: 0, y: 6)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

