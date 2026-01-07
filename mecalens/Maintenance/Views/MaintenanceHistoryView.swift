//
//  MaintenanceHistoryView.swift
//  mecaLens1
//
//  Vue de l'historique des interventions (dépréciée - utilise maintenant VehicleDetailView)
//

import SwiftUI

struct MaintenanceHistoryView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    let vehicle: Vehicle
    @ObservedObject var viewModel: MaintenanceViewModel
    
    var entries: [MaintenanceEntry] {
        viewModel.getEntries(for: vehicle.id)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                if entries.isEmpty {
                    emptyStateView
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(entries) { entry in
                                EntryHistoryCard(entry: entry)
                                    .environmentObject(theme)
                            }
                        }
                        .padding(20)
                    }
                }
            }
            .navigationTitle("Historique")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                    .foregroundColor(theme.primaryColor)
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock.fill")
                .font(.system(size: 60))
                .foregroundColor(theme.textSecondary.opacity(0.5))
            
            Text("Aucun historique")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            Text("Les entrées apparaîtront ici")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
        }
        .padding(.top, 100)
    }
}

// MARK: - Entry History Card
struct EntryHistoryCard: View {
    @EnvironmentObject var theme: ThemeManager
    let entry: MaintenanceEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Date Badge
            HStack {
                Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(entry.entryType.color)
                    .cornerRadius(8)
                
                Spacer()
                
                if let cost = entry.cost {
                    Text("\(String(format: "%.2f", cost)) TND")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(theme.primaryColor)
                }
            }
            
            // Title
            Text(entry.title)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            // Mileage
            Label("\(entry.mileage) km", systemImage: "gauge")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
            
            // Notes
            if !entry.notes.isEmpty {
                Text(entry.notes)
                    .font(.system(size: 14))
                    .foregroundColor(theme.textSecondary)
                    .padding(12)
                    .background(theme.surfaceColor)
                    .cornerRadius(12)
            }
            
            // Photos
            if !entry.photos.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(0..<entry.photos.count, id: \.self) { index in
                            if let image = UIImage(data: entry.photos[index]) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 120, height: 120)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(theme.cardColor)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(theme.borderColor, lineWidth: 1)
        )
        .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
    }
}
