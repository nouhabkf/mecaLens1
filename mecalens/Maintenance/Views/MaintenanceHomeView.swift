// File: MaintenanceHomeView.swift
//
//  MaintenanceHomeView.swift
//  mecaLens1
//
//  Vue principale du carnet d'entretien

import SwiftUI

struct MaintenanceHomeView: View {
    @StateObject private var viewModel = MaintenanceViewModel()
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    @State private var showAddVehicle = false
    @State private var selectedVehicle: Vehicle?
    @State private var showVehicleDetail = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        headerView
                        
                        // Vehicles List
                        if viewModel.vehicles.isEmpty {
                            emptyStateView
                        } else {
                            vehiclesListView
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showAddVehicle) {
                AddVehicleView(viewModel: viewModel)
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
            .fullScreenCover(isPresented: $showVehicleDetail) {
                if let vehicle = selectedVehicle {
                    NavigationStack {
                        VehicleDetailView(vehicle: vehicle, viewModel: viewModel)
                            .environmentObject(theme)
                            .environmentObject(languageManager)
                    }
                }
            }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(theme.primaryColor)
                    .padding(.trailing, 4)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Carnet d'entretien")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                Text("\(viewModel.vehicles.count) véhicule\(viewModel.vehicles.count > 1 ? "s" : "")")
                    .font(.system(size: 16))
                    .foregroundColor(theme.textSecondary)
            }
            
            Spacer()
            
            Button {
                showAddVehicle = true
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(theme.accentGradient)
            }
        }
        .padding(.top, 20)
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "car.fill")
                .font(.system(size: 60))
                .foregroundColor(theme.textSecondary.opacity(0.5))
            
            Text("Aucun véhicule")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            Text("Ajoutez votre premier véhicule pour commencer")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
                .multilineTextAlignment(.center)
            
            Button {
                showAddVehicle = true
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Ajouter un véhicule")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(theme.accentGradient)
                .cornerRadius(12)
            }
        }
        .padding(.top, 100)
    }
    
    // MARK: - Vehicles List
    private var vehiclesListView: some View {
        LazyVStack(spacing: 16) {
            ForEach(viewModel.vehicles) { vehicle in
                Button {
                    selectedVehicle = vehicle
                    showVehicleDetail = true
                } label: {
                    VehicleCard(vehicle: vehicle, viewModel: viewModel)
                        .environmentObject(theme)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}

// MARK: - Vehicle Card
struct VehicleCard: View {
    @EnvironmentObject var theme: ThemeManager
    let vehicle: Vehicle
    let viewModel: MaintenanceViewModel
    
    private var activeEntriesCount: Int {
        viewModel.getEntriesByStatus(for: vehicle.id, status: EntryStatus.active).count
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Photo or Icon
            if let photo = vehicle.photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(theme.primaryColor.opacity(0.2))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: "car.fill")
                        .font(.system(size: 32))
                        .foregroundColor(theme.primaryColor)
                }
            }
            
            // Info
            VStack(alignment: .leading, spacing: 8) {
                Text(vehicle.displayName)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                HStack(spacing: 12) {
                    Label("\(vehicle.currentMileage) km", systemImage: "gauge")
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                    
                    if let plate = vehicle.licensePlate {
                        Text(plate)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(theme.primaryColor)
                    }
                }
                
                // Entries Status
                if activeEntriesCount > 0 {
                    Label("\(activeEntriesCount) à surveiller", systemImage: "bell.fill")
                        .font(.system(size: 12))
                        .foregroundColor(theme.primaryColor)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(theme.textSecondary)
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

