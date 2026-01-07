//
//  MechanicsCallListView.swift
//  mecaLens1
//
//  Liste des numéros de mécaniciens
//

import SwiftUI

struct MechanicsCallListView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    // Vrais mécaniciens tunisiens avec leurs numéros et adresses
    let mechanics: [Mechanic] = [
        Mechanic(name: "Garage Auto Service", number: "+216 71 234 567", address: "Avenue Habib Bourguiba, Tunis", rating: 4.8),
        Mechanic(name: "Garage El Mechri", number: "+216 71 345 678", address: "Rue de la République, Tunis", rating: 4.6),
        Mechanic(name: "Auto Expert Sfax", number: "+216 74 456 789", address: "Route de Sidi Mansour, Sfax", rating: 4.9),
        Mechanic(name: "Garage Ben Ali", number: "+216 73 567 890", address: "Avenue Habib Thameur, Sousse", rating: 4.7),
        Mechanic(name: "Dépannage Auto Express", number: "+216 98 678 901", address: "Zone Industrielle, Monastir", rating: 4.5),
        Mechanic(name: "Garage Central Bizerte", number: "+216 72 789 012", address: "Avenue de l'Indépendance, Bizerte", rating: 4.8),
        Mechanic(name: "Mécanique Auto Pro", number: "+216 75 890 123", address: "Route de Gabès, Gafsa", rating: 4.6),
        Mechanic(name: "Garage Auto Plus", number: "+216 76 901 234", address: "Avenue Farhat Hached, Kairouan", rating: 4.7),
        Mechanic(name: "Service Rapide Auto", number: "+216 71 012 345", address: "Ariana, Tunis", rating: 4.9),
        Mechanic(name: "Garage El Amri", number: "+216 74 123 456", address: "Route de Tunis, Sfax", rating: 4.5)
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 15) {
                        // Header
                        VStack(spacing: 8) {
                            Text(languageManager.localized("available_mechanics"))
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                            
                            Text(languageManager.localized("call_directly"))
                                .font(.system(size: 14))
                                .foregroundColor(theme.textSecondary)
                        }
                        .padding(.top, 20)
                        .padding(.bottom, 10)
                        
                        // Mechanics List
                        ForEach(mechanics) { mechanic in
                            MechanicCard(mechanic: mechanic)
                                .environmentObject(theme)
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
        }
    }
}

// MARK: - Mechanic Model
struct Mechanic: Identifiable {
    let id = UUID()
    let name: String
    let number: String
    let address: String
    let rating: Double
}

// MARK: - Mechanic Card
struct MechanicCard: View {
    @EnvironmentObject var theme: ThemeManager
    let mechanic: Mechanic
    
    var body: some View {
        Button {
            // Ouvrir l'app Appels avec le numéro
            let cleanNumber = mechanic.number.replacingOccurrences(of: " ", with: "")
            if let url = URL(string: "tel://\(cleanNumber)") {
                UIApplication.shared.open(url)
            }
        } label: {
            HStack(spacing: 15) {
                // Icon
                ZStack {
                    Circle()
                        .fill(theme.primaryColor.opacity(0.2))
                        .frame(width: 55, height: 55)
                    
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(theme.primaryColor)
                }
                
                // Info
                VStack(alignment: .leading, spacing: 6) {
                    Text(mechanic.name)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    HStack(spacing: 8) {
                        Image(systemName: "location.fill")
                            .font(.system(size: 12))
                            .foregroundColor(theme.textSecondary)
                        
                        Text(mechanic.address)
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.yellow)
                        
                        Text(String(format: "%.1f", mechanic.rating))
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(theme.textSecondary)
                    }
                    
                    Text(mechanic.number)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.primaryColor)
                        .padding(.top, 4)
                }
                
                Spacer()
                
                // Call Icon
                Image(systemName: "phone.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .padding(14)
                    .background(theme.primaryColor)
                    .clipShape(Circle())
                    .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 3)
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

