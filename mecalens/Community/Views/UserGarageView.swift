//
//  UserGarageView.swift
//  mecaLens1
//
//  Vue du garage collaboratif de l'utilisateur
//

import SwiftUI

struct UserGarageView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @StateObject private var garageService = UserGarageService.shared
    @State private var selectedFilter: GarageFilter = .all
    @State private var selectedSystem: String?
    @State private var showShareSheet = false
    
    enum GarageFilter: String, CaseIterable {
        case all = "Tout"
        case scanned = "Scannées"
        case studied = "Étudiées"
        case observations = "Observations"
    }
    
    var filteredParts: [GaragePart] {
        guard let garage = garageService.userGarage else { return [] }
        
        var parts: [GaragePart] = []
        
        switch selectedFilter {
        case .all:
            parts = garage.scannedParts + garage.studiedParts
        case .scanned:
            parts = garage.scannedParts
        case .studied:
            parts = garage.studiedParts
        case .observations:
            return [] // Géré séparément
        }
        
        if let system = selectedSystem {
            parts = parts.filter { $0.system == system }
        }
        
        return parts.sorted { $0.addedAt > $1.addedAt }
    }
    
    var systems: [String] {
        guard let garage = garageService.userGarage else { return [] }
        let allParts = garage.scannedParts + garage.studiedParts
        return Array(Set(allParts.map { $0.system })).sorted()
    }
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    headerView
                    
                    // Stats
                    statsView
                    
                    // Filters
                    filtersSection
                    
                    // Content
                    if selectedFilter == .observations {
                        observationsSection
                    } else {
                        partsSection
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
        .navigationTitle("Mon garage")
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
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    shareGarage()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundColor(theme.primaryColor)
                }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let shareLink = garageService.userGarage?.shareLink {
                ShareSheet(items: [shareLink])
            }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "garage.fill")
                    .font(.system(size: 28))
                    .foregroundColor(theme.primaryColor)
                
                Text(garageService.userGarage?.name ?? "Mon garage")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(theme.textPrimary)
            }
            
            Text("Vos pièces scannées, étudiées et observations")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 10)
    }
    
    // MARK: - Stats
    private var statsView: some View {
        let garage = garageService.userGarage
        let scannedCount = garage?.scannedParts.count ?? 0
        let studiedCount = garage?.studiedParts.count ?? 0
        let observationsCount = garage?.observations.count ?? 0
        
        return HStack(spacing: 12) {
            StatCard(
                icon: "camera.fill",
                title: "Scannées",
                value: "\(scannedCount)",
                color: theme.primaryColor
            )
            
            StatCard(
                icon: "book.fill",
                title: "Étudiées",
                value: "\(studiedCount)",
                color: .blue
            )
            
            StatCard(
                icon: "note.text",
                title: "Observations",
                value: "\(observationsCount)",
                color: .orange
            )
        }
    }
    
    // MARK: - Filters
    private var filtersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(GarageFilter.allCases, id: \.self) { filter in
                        DiscussionFilterChip(
                            title: filter.rawValue,
                            isSelected: selectedFilter == filter,
                            action: {
                                selectedFilter = filter
                                selectedSystem = nil
                            }
                        )
                    }
                }
            }
            
            // System Filter
            if !systems.isEmpty && selectedFilter != .observations {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        Button {
                            selectedSystem = nil
                        } label: {
                            Text("Tous systèmes")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(selectedSystem == nil ? .white : theme.textPrimary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(selectedSystem == nil ? theme.primaryColor : theme.surfaceColor)
                                .cornerRadius(10)
                        }
                        
                        ForEach(systems, id: \.self) { system in
                            Button {
                                selectedSystem = system
                            } label: {
                                Text(system)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(selectedSystem == system ? .white : theme.textPrimary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedSystem == system ? theme.primaryColor : theme.surfaceColor)
                                    .cornerRadius(10)
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Parts Section
    private var partsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if filteredParts.isEmpty {
                emptyPartsView
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    ForEach(filteredParts) { part in
                        GaragePartCard(part: part)
                            .environmentObject(theme)
                    }
                }
            }
        }
    }
    
    // MARK: - Observations Section
    private var observationsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let observations = garageService.userGarage?.observations, !observations.isEmpty {
                ForEach(observations.sorted { $0.createdAt > $1.createdAt }) { observation in
                    ObservationCard(observation: observation)
                        .environmentObject(theme)
                }
            } else {
                emptyObservationsView
            }
        }
    }
    
    // MARK: - Empty States
    private var emptyPartsView: some View {
        VStack(spacing: 20) {
            Image(systemName: "car.fill")
                .font(.system(size: 50))
                .foregroundColor(theme.textSecondary.opacity(0.5))
            
            Text("Aucune pièce")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            Text("Les pièces que vous scannez ou étudiez apparaîtront ici")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
    
    private var emptyObservationsView: some View {
        VStack(spacing: 20) {
            Image(systemName: "note.text")
                .font(.system(size: 50))
                .foregroundColor(theme.textSecondary.opacity(0.5))
            
            Text("Aucune observation")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            Text("Ajoutez des observations depuis les fiches de pièces")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
    
    // MARK: - Share
    private func shareGarage() {
        if garageService.userGarage?.shareLink == nil {
            let link = garageService.generateShareLink()
            showShareSheet = true
        } else {
            showShareSheet = true
        }
    }
}

// MARK: - Garage Part Card
struct GaragePartCard: View {
    @EnvironmentObject var theme: ThemeManager
    let part: GaragePart
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Source Badge
            HStack {
                Spacer()
                Text(part.source.rawValue)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(part.source == .scanned ? theme.primaryColor : .blue)
                    .cornerRadius(8)
            }
            
            // Part Name
            Text(part.partName)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(theme.textPrimary)
                .lineLimit(2)
            
            // System
            Label(part.system, systemImage: "gearshape.fill")
                .font(.system(size: 12))
                .foregroundColor(theme.textSecondary)
            
            // Date
            Text(formatDate(part.addedAt))
                .font(.system(size: 11))
                .foregroundColor(theme.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.cardColor)
        .cornerRadius(16)
        .shadow(color: theme.shadowColor, radius: 6, x: 0, y: 3)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

// MARK: - Observation Card
struct ObservationCard: View {
    @EnvironmentObject var theme: ThemeManager
    let observation: GarageObservation
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(observation.content)
                .font(.system(size: 15))
                .foregroundColor(theme.textSecondary)
                .lineSpacing(4)
            
            if !observation.photos.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(0..<observation.photoImages.count, id: \.self) { index in
                            Image(uiImage: observation.photoImages[index])
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
            }
            
            Text(formatDate(observation.createdAt))
                .font(.system(size: 12))
                .foregroundColor(theme.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.cardColor)
        .cornerRadius(16)
        .shadow(color: theme.shadowColor, radius: 6, x: 0, y: 3)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Discussion Filter Chip
struct DiscussionFilterChip: View {
    @EnvironmentObject var theme: ThemeManager
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : theme.textPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? theme.primaryColor : theme.surfaceColor)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? theme.primaryColor : theme.borderColor, lineWidth: 1)
                )
        }
    }
}

