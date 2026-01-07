//
//  UserManager.swift
//  mecaLens1
//
//  Created by mac01L04 on 12/11/2025.
//

import SwiftUI
import Foundation

class UserManager: ObservableObject {
    static let shared = UserManager()
    private let authService = AuthService.shared
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    init() {
        print("✅ UserManager initialisé avec backend")
    }

    // MARK: - Backend Authentication Methods
    
    // Enregistrer utilisateur avec le backend
    func registerUser(email: String, password: String, fullName: String = "") async -> Bool {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            try await authService.register(
                email: email,
                password: password,
                fullName: fullName.isEmpty ? email : fullName
            )
            await MainActor.run {
                // Sauvegarder le nom complet si fourni
                if !fullName.isEmpty {
                    updateFullName(fullName)
                }
                isLoading = false
            }
            print("✅ Inscription réussie: \(email)")
            return true
        } catch let error as APIError {
            await MainActor.run {
                isLoading = false
                errorMessage = error.message
            }
            print("❌ Erreur d'inscription: \(error.message)")
            return false
        } catch {
            await MainActor.run {
                isLoading = false
                errorMessage = error.localizedDescription
            }
            print("❌ Erreur inconnue: \(error.localizedDescription)")
            return false
        }
    }
    
    // Authentification avec le backend
    func authenticate(email: String, password: String) async -> Bool {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            print("🔐 UserManager: Attempting login for \(email)")
            try await authService.login(email: email, password: password)
            
            // Wait a moment to ensure state is set
            try? await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
            
            await MainActor.run {
                // Verify authentication was successful
                guard authService.isAuthenticated else {
                    print("⚠️ UserManager: Login completed but isAuthenticated is still false")
                    isLoading = false
                    errorMessage = "Erreur: État d'authentification non mis à jour"
                    return
                }
                
                // Sauvegarder le nom complet si disponible depuis currentUser
                if let fullName = authService.currentUser?.fullName, !fullName.isEmpty {
                    updateFullName(fullName)
                }
                isLoading = false
                errorMessage = nil
            }
            
            print("✅ UserManager: Connexion réussie pour \(email), isAuthenticated = \(authService.isAuthenticated)")
            return authService.isAuthenticated
        } catch let error as APIError {
            await MainActor.run {
                isLoading = false
                errorMessage = error.message
            }
            print("❌ UserManager: Erreur API - \(error.message)")
            return false
        } catch {
            await MainActor.run {
                isLoading = false
                errorMessage = error.localizedDescription
            }
            print("❌ UserManager: Erreur inconnue - \(error.localizedDescription)")
            return false
        }
    }
    
    // Réinitialiser le mot de passe
    func forgotPassword(email: String) async -> Bool {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            try await authService.forgotPassword(email: email)
            await MainActor.run {
                isLoading = false
            }
            print("✅ Email de réinitialisation envoyé: \(email)")
            return true
        } catch let error as APIError {
            await MainActor.run {
                isLoading = false
                errorMessage = error.message
            }
            print("❌ Erreur: \(error.message)")
            return false
        } catch {
            await MainActor.run {
                isLoading = false
                errorMessage = error.localizedDescription
            }
            print("❌ Erreur inconnue: \(error.localizedDescription)")
            return false
        }
    }
    
    // Vérifier si l'utilisateur est connecté
    var isAuthenticated: Bool {
        // Access must be on main thread (SwiftUI views already are)
        return authService.isAuthenticated
    }
    
    // Obtenir l'utilisateur actuel
    var currentUser: AppUser? {
        // Access must be on main thread (SwiftUI views already are)
        return authService.currentUser
    }
    
    // Obtenir le nom complet (depuis UserDefaults ou currentUser)
    var userFullName: String? {
        if let savedName = UserDefaults.standard.string(forKey: "userFullName"), !savedName.isEmpty {
            return savedName
        }
        return currentUser?.fullName
    }
    
    // Mettre à jour le nom complet
    func updateFullName(_ fullName: String) {
        UserDefaults.standard.set(fullName, forKey: "userFullName")
    }
    
    // Déconnexion
    func logout() {
        Task { @MainActor in
            authService.logout()
            // Nettoyer les données locales
            UserDefaults.standard.removeObject(forKey: "userFullName")
        }
    }
}

