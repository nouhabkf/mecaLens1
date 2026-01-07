//
//  StationsMapView.swift
//  mecaLens1
//
//  Carte avec stations proches (Agil, Ola, Total, etc.)
//

import SwiftUI
import MapKit
import CoreLocation

struct StationsMapView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    @StateObject private var locationManager = LocationManager()
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 33.5731, longitude: -7.5898), // Casablanca par défaut
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    @State private var showLocationAlert = false
    @State private var userTrackingMode: MapUserTrackingMode = .none
    
    // Stations de test (à remplacer par des données réelles)
    let stations: [StationLocation] = [
        StationLocation(
            name: "Agil",
            brand: "Agil",
            coordinate: CLLocationCoordinate2D(latitude: 33.5731, longitude: -7.5898),
            address: "Boulevard Mohammed V"
        ),
        StationLocation(
            name: "Ola Energy",
            brand: "Ola",
            coordinate: CLLocationCoordinate2D(latitude: 33.5831, longitude: -7.5998),
            address: "Avenue Hassan II"
        ),
        StationLocation(
            name: "Total",
            brand: "Total",
            coordinate: CLLocationCoordinate2D(latitude: 33.5631, longitude: -7.5798),
            address: "Route de Rabat"
        ),
        StationLocation(
            name: "Shell",
            brand: "Shell",
            coordinate: CLLocationCoordinate2D(latitude: 33.5931, longitude: -7.6098),
            address: "Boulevard Zerktouni"
        ),
        StationLocation(
            name: "Afriquia",
            brand: "Afriquia",
            coordinate: CLLocationCoordinate2D(latitude: 33.5531, longitude: -7.5698),
            address: "Avenue des FAR"
        )
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Map avec affichage de la localisation de l'utilisateur
                Map(
                    coordinateRegion: $region,
                    showsUserLocation: true,
                    userTrackingMode: $userTrackingMode,
                    annotationItems: stations
                ) { station in
                    MapAnnotation(coordinate: station.coordinate) {
                        VStack(spacing: 4) {
                            Image(systemName: "fuelpump.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.white)
                                .padding(10)
                                .background(stationColor(for: station.brand))
                                .clipShape(Circle())
                                .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 3)
                            
                            Text(station.name)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(theme.textPrimary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(theme.cardColor)
                                .cornerRadius(8)
                                .shadow(color: theme.shadowColor, radius: 3, x: 0, y: 2)
                        }
                    }
                }
                .ignoresSafeArea()
                
                // Location Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            requestLocation()
                            // Activer le suivi de la localisation quand on clique sur le bouton
                            userTrackingMode = .follow
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                userTrackingMode = .none
                            }
                        } label: {
                            Image(systemName: "location.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(16)
                                .background(theme.primaryColor)
                                .clipShape(Circle())
                                .shadow(color: theme.shadowColor, radius: 10, x: 0, y: 5)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 20)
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
            .onAppear {
                requestLocation()
            }
            .alert(languageManager.localized("location_permission"), isPresented: $showLocationAlert) {
                Button(languageManager.localized("settings_button")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button(languageManager.localized("cancel"), role: .cancel) {}
            } message: {
                Text(languageManager.localized("location_message_stations"))
            }
        }
    }
    
    private func requestLocation() {
        locationManager.requestLocation { success in
            if success, let location = locationManager.currentLocation {
                withAnimation(.easeInOut(duration: 0.5)) {
                    region = MKCoordinateRegion(
                        center: location.coordinate,
                        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                    )
                }
            } else {
                showLocationAlert = true
            }
        }
    }
    
    private func stationColor(for brand: String) -> Color {
        switch brand.lowercased() {
        case "agil":
            return Color.blue
        case "ola":
            return Color.green
        case "total":
            return Color.red
        case "shell":
            return Color.yellow
        case "afriquia":
            return theme.primaryColor
        default:
            return theme.primaryColor
        }
    }
}

// MARK: - Station Location Model
struct StationLocation: Identifiable {
    let id = UUID()
    let name: String
    let brand: String
    let coordinate: CLLocationCoordinate2D
    let address: String
}

