//
//  MapsMainView.swift
//  mecaLens1
//
//  Vue principale Maps avec 3 boutons (SOS, Mécaniciens, Stations)
//

import SwiftUI

struct MapsMainView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    @State private var showSOS = false
    @State private var showMechanics = false
    @State private var showStations = false
    
    var body: some View {
        ZStack {
            // Background gradient
            theme.primaryGradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Main Content
                ScrollView {
                    VStack(spacing: 30) {
                        // Title Section
                        titleSection
                        
                        // Three Main Buttons
                        VStack(spacing: 20) {
                            // SOS Button
                            MapsActionButton(
                                icon: "exclamationmark.triangle.fill",
                                title: languageManager.localized("sos"),
                                subtitle: languageManager.localized("sos_numbers"),
                                gradient: LinearGradient(
                                    colors: [Color(red: 0.6, green: 0.4, blue: 0.8).opacity(0.8), Color(red: 0.7, green: 0.5, blue: 0.9).opacity(0.9)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                action: {
                                    showSOS = true
                                }
                            )
                            
                            // Mechanics Button
                            MapsActionButton(
                                icon: "wrench.and.screwdriver.fill",
                                title: languageManager.localized("mechanics_nearby"),
                                subtitle: languageManager.localized("find_mechanic"),
                                gradient: LinearGradient(
                                    colors: [theme.primaryColor.opacity(0.8), theme.accentColor.opacity(0.9)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                action: {
                                    showMechanics = true
                                }
                            )
                            
                            // Stations Button
                            MapsActionButton(
                                icon: "fuelpump.fill",
                                title: languageManager.localized("stations_nearby"),
                                subtitle: languageManager.localized("stations_subtitle"),
                                gradient: LinearGradient(
                                    colors: [Color.blue.opacity(0.8), Color.cyan.opacity(0.9)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                action: {
                                    showStations = true
                                }
                            )
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                    .padding(.bottom, 100)
                }
            }
        }
        .sheet(isPresented: $showSOS) {
            SOSView()
                .environmentObject(theme)
                .environmentObject(languageManager)
        }
        .sheet(isPresented: $showMechanics) {
            MechanicsView()
                .environmentObject(theme)
                .environmentObject(languageManager)
        }
        .sheet(isPresented: $showStations) {
            StationsMapView()
                .environmentObject(theme)
                .environmentObject(languageManager)
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(theme.textPrimary)
                    .shadow(color: theme.shadowColor, radius: 3)
            }
            
            Spacer()
            
            Text(languageManager.localized("maps"))
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(theme.textPrimary)
                .shadow(color: theme.shadowColor, radius: 2)
            
            Spacer()
            
            Image(systemName: "arrow.left.circle.fill")
                .font(.system(size: 28))
                .foregroundColor(.clear)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 15)
    }
    
    // MARK: - Title Section
    private var titleSection: some View {
        VStack(spacing: 16) {
            // Animated map icon with gradient
            ZStack {
                // Outer glow
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [theme.primaryColor.opacity(0.2), theme.accentColor.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                    .blur(radius: 10)
                
                // Main circle with gradient
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [theme.primaryColor.opacity(0.15), theme.accentColor.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 110, height: 110)
                
                Image(systemName: "map.fill")
                    .font(.system(size: 50, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [theme.primaryColor, theme.accentColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: theme.shadowColor.opacity(0.3), radius: 5, x: 0, y: 2)
            }
            .shadow(color: theme.shadowColor.opacity(0.4), radius: 20, x: 0, y: 10)
            
            VStack(spacing: 8) {
                Text(languageManager.localized("breakdown_services"))
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                    .shadow(color: theme.shadowColor.opacity(0.2), radius: 2, x: 0, y: 1)
                
                Text(languageManager.localized("find_help"))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .lineSpacing(4)
            }
        }
        .padding(.top, 30)
        .padding(.bottom, 10)
    }
}

// MARK: - Maps Action Button
struct MapsActionButton: View {
    @EnvironmentObject var theme: ThemeManager
    @State private var isPressed = false
    let icon: String
    let title: String
    let subtitle: String
    let gradient: LinearGradient
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                // Icon with animated gradient
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(gradient.opacity(0.3))
                        .frame(width: 80, height: 80)
                        .blur(radius: 8)
                    
                    // Main circle
                    Circle()
                        .fill(gradient)
                        .frame(width: 70, height: 70)
                        .shadow(color: theme.shadowColor.opacity(0.5), radius: 15, x: 0, y: 8)
                    
                    Image(systemName: icon)
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                }
                
                // Text
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Text(subtitle)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(theme.textSecondary)
                }
                
                Spacer()
                
                // Arrow with animation
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(theme.textSecondary)
                    .offset(x: isPressed ? 5 : 0)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(theme.cardColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(
                                LinearGradient(
                                    colors: [theme.primaryColor.opacity(0.2), Color.clear],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
            .shadow(color: theme.shadowColor.opacity(0.3), radius: 15, x: 0, y: 8)
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = pressing
            }
        }, perform: {})
    }
}

