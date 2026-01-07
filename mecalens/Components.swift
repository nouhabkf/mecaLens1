//
//  Components.swift
//  mecaLens1
//
//  Reusable UI Components
//

import SwiftUI

// MARK: - Scale Button Style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Recommended Part Card
struct RecommendedPartCard: View {
    @EnvironmentObject var theme: ThemeManager
    let part: Part
    var onTap: (() -> Void)? = nil
    @State private var showEducationalSheet = false
    
    var body: some View {
        Button {
            showEducationalSheet = true
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                // Image de la pièce
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(theme.warningColor.opacity(0.2))
                        .frame(width: 140, height: 100)
                    
                    Image(systemName: part.icon)
                        .font(.system(size: 40))
                        .foregroundColor(theme.warningColor)
                    
                    // Badge IA
                    VStack {
                        HStack {
                            Spacer()
                            Image(systemName: "sparkles")
                                .font(.system(size: 12))
                                .foregroundColor(.white)
                                .padding(6)
                                .background(Circle().fill(theme.warningColor))
                                .padding(6)
                        }
                        Spacer()
                    }
                }
                
                // Nom de la pièce
                Text(part.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                // Badge recommandé avec IA
                HStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 10))
                        .foregroundColor(theme.warningColor)
                    Text("IA Recommandé")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(theme.warningColor)
                }
            }
            .frame(width: 140)
            .padding(12)
            .background(theme.cardColor)
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(theme.warningColor.opacity(0.3), lineWidth: 1.5)
            )
            .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
        }
        .buttonStyle(ScaleButtonStyle())
        .sheet(isPresented: $showEducationalSheet) {
            AIEducationalSheetView(part: part)
                .environmentObject(theme)
        }
    }
}

// MARK: - Side Menu View
struct SideMenuView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var notifStore: NotificationsStore
    @Binding var showMenu: Bool
    @Binding var showProfile: Bool
    @Binding var showFavorites: Bool
    @Binding var showHistory: Bool
    @Binding var showStatistics: Bool
    @Binding var showHelp: Bool
    @Binding var showAbout: Bool
    
    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                // Header
                HStack {
                    Text("Menu")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Spacer()
                    
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            showMenu = false
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(theme.textSecondary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 30)
                
                // Menu Items
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        MenuItem(
                            icon: "person.circle.fill",
                            title: "Profil",
                            action: {
                                showMenu = false
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    showProfile = true
                                }
                            }
                        )
                        
                        MenuItem(
                            icon: "heart.fill",
                            title: "Favoris",
                            action: {
                                showMenu = false
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    showFavorites = true
                                }
                            }
                        )
                        
                        MenuItem(
                            icon: "clock.fill",
                            title: "Historique",
                            action: {
                                showMenu = false
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    showHistory = true
                                }
                            }
                        )
                        
                        MenuItem(
                            icon: "chart.bar.fill",
                            title: "Statistiques",
                            action: {
                                showMenu = false
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    showStatistics = true
                                }
                            }
                        )
                        
                        Divider()
                            .padding(.vertical, 8)
                        
                        MenuItem(
                            icon: "questionmark.circle.fill",
                            title: "Aide",
                            action: {
                                showMenu = false
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    showHelp = true
                                }
                            }
                        )
                        
                        MenuItem(
                            icon: "info.circle.fill",
                            title: "À propos",
                            action: {
                                showMenu = false
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    showAbout = true
                                }
                            }
                        )
                    }
                    .padding(.horizontal, 20)
                }
                
                Spacer()
            }
            .frame(width: 280)
            .background(theme.surfaceColor)
            .shadow(color: theme.shadowColor, radius: 20, x: 5, y: 0)
            
            Spacer()
        }
    }
}

// MARK: - Menu Item
struct MenuItem: View {
    @EnvironmentObject var theme: ThemeManager
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(theme.primaryColor)
                    .frame(width: 30)
                
                Text(title)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(theme.textPrimary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textSecondary)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(theme.cardColor)
            .cornerRadius(12)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Rounded Corner Extension
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

