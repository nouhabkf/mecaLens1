//
//  AIEducationalSheetView.swift
//  mecaLens1
//
//  Vue professionnelle pour afficher les fiches éducatives générées par IA
//

import SwiftUI

struct AIEducationalSheetView: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    let part: Part
    @StateObject private var aiService = AIRecommendationService()
    @State private var educationalSheet: EducationalSheet?
    @State private var isLoading = true
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                if isLoading {
                    VStack(spacing: 20) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: theme.primaryColor))
                            .scaleEffect(1.5)
                        Text("Génération de la fiche éducative...")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(theme.textPrimary)
                    }
                } else if let error = errorMessage {
                    VStack(spacing: 20) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(theme.errorColor)
                        Text(error)
                            .font(.system(size: 16))
                            .foregroundColor(theme.textPrimary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                        Button("Réessayer") {
                            Task {
                                await loadEducationalSheet()
                            }
                        }
                        .padding(.horizontal, 30)
                        .padding(.vertical, 14)
                        .background(theme.accentGradient)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                    }
                } else if let sheet = educationalSheet {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Header professionnel
                            VStack(alignment: .leading, spacing: 15) {
                                HStack {
                                    ZStack {
                                        Circle()
                                            .fill(theme.primaryColor.opacity(0.2))
                                            .frame(width: 60, height: 60)
                                        
                                        Image(systemName: part.icon)
                                            .font(.system(size: 28, weight: .semibold))
                                            .foregroundColor(theme.primaryColor)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(sheet.title)
                                            .font(.system(size: 24, weight: .bold))
                                            .foregroundColor(theme.textPrimary)
                                        
                                        HStack(spacing: 6) {
                                            Image(systemName: "sparkles")
                                                .font(.system(size: 12))
                                                .foregroundColor(theme.primaryColor)
                                            Text("Généré par IA")
                                                .font(.system(size: 12, weight: .medium))
                                                .foregroundColor(theme.textSecondary)
                                        }
                                    }
                                    
                                    Spacer()
                                }
                            }
                            .padding(20)
                            .background(theme.cardColor)
                            .cornerRadius(20)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(theme.primaryColor.opacity(0.3), lineWidth: 1.5)
                            )
                            .shadow(color: theme.shadowColor, radius: 10, x: 0, y: 5)
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                            
                            // Description
                            InfoCard(
                                title: "Description",
                                icon: "doc.text.fill",
                                iconColor: theme.primaryColor,
                                content: sheet.description
                            )
                            .environmentObject(theme)
                            
                            // Grille de 2x2 pour les sections principales (taille égale)
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 15),
                                GridItem(.flexible(), spacing: 15)
                            ], spacing: 15) {
                                // Points Clés
                                if !sheet.keyPoints.isEmpty {
                                    CompactInfoCard(
                                        title: "Points Clés",
                                        icon: "star.fill",
                                        iconColor: theme.warningColor,
                                        items: sheet.keyPoints
                                    )
                                    .environmentObject(theme)
                                }
                                
                                // Spécifications Techniques
                                if !sheet.technicalSpecs.isEmpty {
                                    CompactInfoCard(
                                        title: "Spécifications",
                                        icon: "gearshape.2.fill",
                                        iconColor: theme.primaryColor,
                                        items: sheet.technicalSpecs
                                    )
                                    .environmentObject(theme)
                                }
                                
                                // Conseils de Maintenance
                                if !sheet.maintenanceTips.isEmpty {
                                    CompactInfoCard(
                                        title: "Maintenance",
                                        icon: "wrench.and.screwdriver.fill",
                                        iconColor: theme.successColor,
                                        items: sheet.maintenanceTips
                                    )
                                    .environmentObject(theme)
                                }
                                
                                // Problèmes Courants
                                if !sheet.commonIssues.isEmpty {
                                    CompactInfoCard(
                                        title: "Problèmes",
                                        icon: "exclamationmark.triangle.fill",
                                        iconColor: theme.errorColor,
                                        items: sheet.commonIssues
                                    )
                                    .environmentObject(theme)
                                }
                            }
                            .padding(.horizontal, 20)
                            
                            // Bouton régénérer
                            Button {
                                Task {
                                    await loadEducationalSheet()
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "arrow.clockwise")
                                        .font(.system(size: 18, weight: .semibold))
                                    Text("Régénérer la fiche")
                                        .font(.system(size: 17, weight: .semibold))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(theme.accentGradient)
                                .cornerRadius(15)
                                .shadow(color: theme.shadowColor, radius: 10, x: 0, y: 5)
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 30)
                        }
                        .padding(.vertical, 10)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Retour")
                                .font(.system(size: 16, weight: .medium))
                        }
                        .foregroundColor(theme.primaryColor)
                    }
                }
            }
            .task {
                await loadEducationalSheet()
            }
        }
    }
    
    private func loadEducationalSheet() async {
        isLoading = true
        errorMessage = nil
        
        do {
            educationalSheet = try await aiService.generateEducationalSheet(for: part.name)
        } catch {
            errorMessage = "Erreur lors de la génération: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
}

// MARK: - Info Card (pour la description)
struct InfoCard: View {
    @EnvironmentObject var theme: ThemeManager
    let title: String
    let icon: String
    let iconColor: Color
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(iconColor.opacity(0.15))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(iconColor)
                }
                
                Text(title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(theme.textPrimary)
            }
            
            Text(content)
                .font(.system(size: 15))
                .foregroundColor(theme.textSecondary)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.cardColor)
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(iconColor.opacity(0.2), lineWidth: 1.5)
        )
        .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
        .padding(.horizontal, 20)
    }
}

// MARK: - Compact Info Card (pour les sections en grille - taille égale)
struct CompactInfoCard: View {
    @EnvironmentObject var theme: ThemeManager
    let title: String
    let icon: String
    let iconColor: Color
    let items: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            // Header avec icône
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(iconColor.opacity(0.15))
                        .frame(width: 36, height: 36)
                    
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(iconColor)
                }
                
                Text(title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                    .lineLimit(1)
            }
            
            // Liste des items
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(items.prefix(3).enumerated()), id: \.offset) { index, item in
                    HStack(alignment: .top, spacing: 10) {
                        Circle()
                            .fill(iconColor.opacity(0.3))
                            .frame(width: 6, height: 6)
                            .padding(.top, 6)
                        
                        Text(item)
                            .font(.system(size: 13))
                            .foregroundColor(theme.textSecondary)
                            .lineLimit(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                
                // Indicateur si plus d'items
                if items.count > 3 {
                    Text("+ \(items.count - 3) autre\(items.count - 3 > 1 ? "s" : "")")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(iconColor)
                        .padding(.top, 4)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(minHeight: 200) // Taille minimale égale pour toutes les cartes
        .background(theme.cardColor)
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(iconColor.opacity(0.2), lineWidth: 1.5)
        )
        .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
    }
}
