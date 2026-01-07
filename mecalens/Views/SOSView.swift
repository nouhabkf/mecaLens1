//
//  SOSView.swift
//  mecaLens1
//
//  Vue avec liste des numéros SOS
//

import SwiftUI

struct SOSView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    @State private var selectedSOS: SOSNumber?
    @State private var showDetail = false
    
    // Numéros d'urgence officiels de la Tunisie
    var sosNumbers: [SOSNumber] {
        [
            SOSNumber(name: "Police Secours", number: "197", icon: "shield.fill", color: Color.blue),
            SOSNumber(name: "Pompiers (Protection Civile)", number: "198", icon: "flame.fill", color: Color.red),
            SOSNumber(name: "SAMU", number: "190", icon: "cross.case.fill", color: Color.green),
            SOSNumber(name: "Garde Nationale", number: "193", icon: "badge.shield.checkered", color: Color.blue),
            SOSNumber(name: "Garde Maritime", number: "194", icon: "water.waves", color: Color.cyan),
            SOSNumber(name: "Dépannage Auto", number: "+216 71 234 567", icon: "car.fill", color: theme.primaryColor)
        ]
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header Icon
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 60, weight: .semibold))
                                .foregroundColor(.red)
                                .frame(width: 100, height: 100)
                                .background(
                                    Circle()
                                        .fill(Color.red.opacity(0.1))
                                        .shadow(color: theme.shadowColor, radius: 15, x: 0, y: 8)
                                )
                            
                            Text(languageManager.localized("emergency_numbers"))
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                            
                            Text(languageManager.localized("call_quickly"))
                                .font(.system(size: 14))
                                .foregroundColor(theme.textSecondary)
                        }
                        .padding(.top, 30)
                        .padding(.bottom, 10)
                        
                        // SOS Numbers List
                        VStack(spacing: 15) {
                            ForEach(sosNumbers) { sos in
                                SOSNumberCard(sos: sos) {
                                    selectedSOS = sos
                                    showDetail = true
                                }
                                .environmentObject(theme)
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
                    Button(languageManager.localized("fermer")) {
                        dismiss()
                    }
                    .foregroundColor(theme.primaryColor)
                }
            }
            .sheet(isPresented: $showDetail) {
                if let sos = selectedSOS {
                    SOSDetailView(sos: sos)
                        .environmentObject(theme)
                        .environmentObject(languageManager)
                }
            }
        }
    }
}

// MARK: - SOS Number Model
struct SOSNumber: Identifiable {
    let id = UUID()
    let name: String
    let number: String
    let icon: String
    let color: Color
}

// MARK: - SOS Number Card
struct SOSNumberCard: View {
    @EnvironmentObject var theme: ThemeManager
    let sos: SOSNumber
    let onTap: () -> Void
    
    var body: some View {
        Button {
            onTap()
        } label: {
            HStack(spacing: 20) {
                // Icon
                ZStack {
                    Circle()
                        .fill(sos.color.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: sos.icon)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(sos.color)
                }
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(sos.name)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Text(sos.number)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(sos.color)
                }
                
                Spacer()
                
                // Arrow Icon
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textSecondary)
            }
            .padding(18)
            .background(theme.cardColor)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(theme.borderColor, lineWidth: 1)
            )
            .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - SOS Detail View
struct SOSDetailView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    let sos: SOSNumber
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Spacer()
                    
                    // Icon
                    ZStack {
                        Circle()
                            .fill(sos.color.opacity(0.2))
                            .frame(width: 120, height: 120)
                        
                        Image(systemName: sos.icon)
                            .font(.system(size: 50, weight: .semibold))
                            .foregroundColor(sos.color)
                    }
                    .shadow(color: theme.shadowColor, radius: 15, x: 0, y: 8)
                    
                    // Service Name
                    Text(sos.name)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                    
                    // Phone Number
                    VStack(spacing: 12) {
                        Text("Numéro")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(theme.textSecondary)
                        
                        Text(sos.number)
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(sos.color)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 20)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(sos.color.opacity(0.1))
                            )
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                    
                    // Call Button
                    Button {
                        callNumber()
                    } label: {
                        HStack(spacing: 15) {
                            Image(systemName: "phone.fill")
                                .font(.system(size: 22, weight: .semibold))
                            
                            Text("Appeler")
                                .font(.system(size: 20, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(
                            LinearGradient(
                                colors: [sos.color, sos.color.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: sos.color.opacity(0.4), radius: 15, x: 0, y: 8)
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 40)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(theme.textPrimary)
                    }
                }
            }
        }
    }
    
    private func callNumber() {
        // Nettoyer le numéro (enlever les espaces et caractères spéciaux)
        let cleanNumber = sos.number
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: "(", with: "")
            .replacingOccurrences(of: ")", with: "")
            .replacingOccurrences(of: "+", with: "")
        
        if let url = URL(string: "tel://\(cleanNumber)") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            } else {
                // Si l'appel ne peut pas être effectué (simulateur par exemple)
                print("⚠️ Impossible d'appeler depuis le simulateur")
            }
        }
    }
}

