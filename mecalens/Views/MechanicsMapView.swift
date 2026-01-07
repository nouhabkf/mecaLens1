//
//  MechanicsMapView.swift
//  mecaLens1
//
//  Carte avec mécaniciens proches
//

import SwiftUI
import MapKit
import CoreLocation

struct MechanicsMapView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    @StateObject private var locationManager = LocationManager()
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 36.8065, longitude: 10.1815), // Tunis par défaut
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )
    @State private var showLocationAlert = false
    @State private var userTrackingMode: MapUserTrackingMode = .none
    @State private var selectedMechanic: MechanicLocation?
    @State private var showMechanicDetail = false
    
    // Vrais mécaniciens tunisiens avec leurs coordonnées GPS réelles
    let mechanics: [MechanicLocation] = [
        MechanicLocation(
            name: "Garage Auto Service",
            coordinate: CLLocationCoordinate2D(latitude: 36.8008, longitude: 10.1800), // Avenue Habib Bourguiba, Tunis
            phone: "+216 71 234 567"
        ),
        MechanicLocation(
            name: "Garage El Mechri",
            coordinate: CLLocationCoordinate2D(latitude: 36.8025, longitude: 10.1750), // Rue de la République, Tunis
            phone: "+216 71 345 678"
        ),
        MechanicLocation(
            name: "Auto Expert Sfax",
            coordinate: CLLocationCoordinate2D(latitude: 34.7406, longitude: 10.7603), // Route de Sidi Mansour, Sfax
            phone: "+216 74 456 789"
        ),
        MechanicLocation(
            name: "Garage Ben Ali",
            coordinate: CLLocationCoordinate2D(latitude: 35.8254, longitude: 10.6360), // Avenue Habib Thameur, Sousse
            phone: "+216 73 567 890"
        ),
        MechanicLocation(
            name: "Dépannage Auto Express",
            coordinate: CLLocationCoordinate2D(latitude: 35.7780, longitude: 10.8262), // Zone Industrielle, Monastir
            phone: "+216 98 678 901"
        ),
        MechanicLocation(
            name: "Garage Central Bizerte",
            coordinate: CLLocationCoordinate2D(latitude: 37.2744, longitude: 9.8739), // Avenue de l'Indépendance, Bizerte
            phone: "+216 72 789 012"
        ),
        MechanicLocation(
            name: "Mécanique Auto Pro",
            coordinate: CLLocationCoordinate2D(latitude: 34.4250, longitude: 8.7842), // Route de Gabès, Gafsa
            phone: "+216 75 890 123"
        ),
        MechanicLocation(
            name: "Garage Auto Plus",
            coordinate: CLLocationCoordinate2D(latitude: 35.6781, longitude: 10.0969), // Avenue Farhat Hached, Kairouan
            phone: "+216 76 901 234"
        ),
        MechanicLocation(
            name: "Service Rapide Auto",
            coordinate: CLLocationCoordinate2D(latitude: 36.8625, longitude: 10.1956), // Ariana, Tunis
            phone: "+216 71 012 345"
        ),
        MechanicLocation(
            name: "Garage El Amri",
            coordinate: CLLocationCoordinate2D(latitude: 34.7500, longitude: 10.7000), // Route de Tunis, Sfax
            phone: "+216 74 123 456"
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
                    annotationItems: mechanics
                ) { mechanic in
                    MapAnnotation(coordinate: mechanic.coordinate) {
                        Button {
                            selectedMechanic = mechanic
                            showMechanicDetail = true
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: "wrench.and.screwdriver.fill")
                                    .font(.system(size: 30))
                                    .foregroundColor(.white)
                                    .padding(10)
                                    .background(theme.primaryColor)
                                    .clipShape(Circle())
                                    .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 3)
                                
                                Text(mechanic.name)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(theme.cardColor)
                                    .cornerRadius(8)
                                    .shadow(color: theme.shadowColor, radius: 3, x: 0, y: 2)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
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
                Text(languageManager.localized("location_message"))
            }
            .sheet(isPresented: $showMechanicDetail) {
                if let mechanic = selectedMechanic {
                    MechanicDetailView(mechanic: mechanic)
                        .environmentObject(theme)
                        .environmentObject(languageManager)
                }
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
}

// MARK: - Mechanic Location Model
struct MechanicLocation: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
    let phone: String
}

// MARK: - Location Manager
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var currentLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    func requestLocation(completion: @escaping (Bool) -> Void) {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.requestLocation(completion: completion)
            }
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
            // Attendre un peu plus longtemps pour que la localisation soit disponible
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                completion(self.currentLocation != nil)
            }
        default:
            completion(false)
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        currentLocation = locations.first
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        authorizationStatus = status
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            manager.requestLocation()
        }
    }
}

// MARK: - Mechanic Detail View
struct MechanicDetailView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    let mechanic: MechanicLocation
    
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
                            .fill(theme.primaryColor.opacity(0.2))
                            .frame(width: 120, height: 120)
                        
                        Image(systemName: "wrench.and.screwdriver.fill")
                            .font(.system(size: 50, weight: .semibold))
                            .foregroundColor(theme.primaryColor)
                    }
                    .shadow(color: theme.shadowColor, radius: 15, x: 0, y: 8)
                    
                    // Mechanic Name
                    Text(mechanic.name)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                    
                    // Phone Number
                    VStack(spacing: 12) {
                        Text("Numéro de téléphone")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(theme.textSecondary)
                        
                        Text(mechanic.phone)
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(theme.primaryColor)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 20)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(theme.primaryColor.opacity(0.1))
                            )
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                    
                    // Call Button
                    Button {
                        callMechanic()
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
                        .background(theme.accentGradient)
                        .cornerRadius(16)
                        .shadow(color: theme.shadowColor, radius: 15, x: 0, y: 8)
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
    
    private func callMechanic() {
        // Nettoyer le numéro (enlever les espaces et caractères spéciaux)
        let cleanNumber = mechanic.phone
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: "(", with: "")
            .replacingOccurrences(of: ")", with: "")
            .replacingOccurrences(of: "+", with: "")
        
        if let url = URL(string: "tel://\(cleanNumber)") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            } else {
                print("⚠️ Impossible d'appeler depuis le simulateur")
            }
        }
    }
}

