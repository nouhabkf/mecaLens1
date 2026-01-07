//
//  AuthService.swift
//  mecaLens1
//
//  Created by mac01L04 on 12/11/2025.
//

import Foundation
import SwiftUI

// MARK: - API Error
struct APIError: Error {
    let message: String
    let code: Int?
    
    init(_ message: String, code: Int? = nil) {
        self.message = message
        self.code = code
    }
}

// MARK: - Login Response Models
struct LoginResponse: Codable {
    let success: Bool
    let message: String
    let token: String?
    let user: UserData?
    
    // Support for nested data structure (if backend uses it)
    let data: LoginData?
    
    struct LoginData: Codable {
        let user: UserData
        let token: String?
    }
    
    struct UserData: Codable {
        // Backend sends id as Int, but we need String for compatibility
        let id: Int
        let email: String
        let username: String?  // Backend sends "username"
        let fullName: String?  // Keep for compatibility (some backends use full_name)
        
        enum CodingKeys: String, CodingKey {
            case id
            case email
            case username
            case fullName = "full_name"
        }
        
        // Helper to convert to string ID for compatibility
        var idString: String {
            return String(id)
        }
    }
}

// MARK: - Register Response Models
struct RegisterResponse: Codable {
    let success: Bool
    let message: String
    let data: RegisterData?
    
    struct RegisterData: Codable {
        let user: UserData
    }
    
    struct UserData: Codable {
        let id: String
        let email: String
        let fullName: String?
        
        enum CodingKeys: String, CodingKey {
            case id
            case email
            case fullName = "full_name"
        }
    }
}

// MARK: - Internal User Model (for app use)
struct AppUser: Codable {
    let id: String
    let email: String
    let fullName: String?
    
    init(id: String, email: String, fullName: String?) {
        self.id = id
        self.email = email
        self.fullName = fullName
    }
    
    init(from backendUser: LoginResponse.UserData) {
        self.id = String(backendUser.id)
        self.email = backendUser.email
        self.fullName = backendUser.fullName ?? backendUser.username
    }
}

// MARK: - Auth Service
class AuthService: ObservableObject {
    static let shared = AuthService()
    
    @Published var isAuthenticated = false
    @Published var currentUser: AppUser?
    
    private let BASE_URL = "https://paityn-womanly-maryjane.ngrok-free.dev"
    private var authToken: String?
    
    private init() {
        // Charger l'état d'authentification depuis UserDefaults
        loadAuthState()
    }
    
    // MARK: - Authentication Methods
    
    func register(email: String, password: String, fullName: String) async throws {
        guard let url = URL(string: "\(BASE_URL)/auth/register") else {
            throw APIError("URL invalide")
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("ngrok-skip-browser-warning", forHTTPHeaderField: "ngrok-skip-browser-warning")
        
        var body: [String: Any] = [
            "email": email,
            "password": password
        ]
        if !fullName.isEmpty {
            body["full_name"] = fullName
        }
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode != 200 && httpResponse.statusCode != 201 {
                    if let errorDict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = errorDict["message"] as? String {
                        throw APIError(message, code: httpResponse.statusCode)
                    }
                    throw APIError("Erreur d'inscription", code: httpResponse.statusCode)
                }
            }
            
            let decoder = JSONDecoder()
            let registerResponse = try decoder.decode(RegisterResponse.self, from: data)
            
            guard registerResponse.success, let registerData = registerResponse.data else {
                throw APIError(registerResponse.message.isEmpty ? "Échec de l'inscription" : registerResponse.message)
            }
            
            // Update state on MainActor (required for @Published properties)
            await MainActor.run { [weak self] in
                guard let self = self else { return }
                // Convertir RegisterResponse.UserData en AppUser
                let appUser = AppUser(
                    id: String(registerData.user.id),
                    email: registerData.user.email,
                    fullName: registerData.user.fullName
                )
                self.currentUser = appUser
                self.isAuthenticated = true
                self.saveAuthState()
                
                // Explicitly trigger SwiftUI update
                self.objectWillChange.send()
                print("✅ AuthService: Registration success - isAuthenticated = true, user = \(appUser.email)")
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError("Erreur réseau: \(error.localizedDescription)")
        }
    }
    
    func login(email: String, password: String) async throws {
        // Validation basique
        guard !email.isEmpty, !password.isEmpty else {
            throw APIError("L'email et le mot de passe sont requis")
        }
        
        guard let url = URL(string: "\(BASE_URL)/auth/login") else {
            throw APIError("URL invalide")
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("ngrok-skip-browser-warning", forHTTPHeaderField: "ngrok-skip-browser-warning")
        
        let body: [String: Any] = [
            "email": email,
            "password": password
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode != 200 {
                    if let errorDict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = errorDict["message"] as? String {
                        throw APIError(message, code: httpResponse.statusCode)
                    }
                    throw APIError("Erreur de connexion", code: httpResponse.statusCode)
                }
            }
            
            // Debug: Print raw response
            if let jsonString = String(data: data, encoding: .utf8) {
                print("📥 AuthService: Raw response from backend: \(jsonString)")
            }
            
            let decoder = JSONDecoder()
            let loginResponse: LoginResponse
            
            // Try to decode the response
            do {
                loginResponse = try decoder.decode(LoginResponse.self, from: data)
            } catch {
                print("❌ AuthService: Failed to decode response - \(error)")
                // Try to see what we got
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    print("❌ AuthService: Response JSON: \(json)")
                }
                throw APIError("Format de réponse invalide du serveur")
            }
            
            print("📥 AuthService: Parsed response - success: \(loginResponse.success), message: '\(loginResponse.message)', token: \(loginResponse.token ?? "nil"), user exists: \(loginResponse.user != nil), data exists: \(loginResponse.data != nil)")
            
            // CRITICAL: Check if login was successful
            guard loginResponse.success else {
                let errorMessage = loginResponse.message.isEmpty ? "Échec de la connexion" : loginResponse.message
                print("❌ AuthService: Backend returned success=false with message: '\(errorMessage)'")
                throw APIError(errorMessage)
            }
            
            // Backend can send user/token either directly or in data object
            // Try to get user from direct fields first, then from data object
            let userData: LoginResponse.UserData
            let token: String?
            
            if let directUser = loginResponse.user {
                // Backend sent user and token directly at root level
                userData = directUser
                token = loginResponse.token
                print("✅ AuthService: Using direct user/token from root level")
            } else if let nestedData = loginResponse.data {
                // Backend sent user and token in data object
                userData = nestedData.user
                token = nestedData.token
                print("✅ AuthService: Using user/token from data object")
            } else {
                print("❌ AuthService: No user data found in response (neither root level nor data object)")
                throw APIError("Réponse serveur incomplète: données utilisateur manquantes")
            }
            
            // Update state on MainActor (required for @Published properties)
            // Directly update on MainActor to trigger SwiftUI observers
            await MainActor.run { [weak self] in
                guard let self = self else { return }
                
                // Convert backend UserData to AppUser (with String ID)
                let appUser = AppUser(from: userData)
                
                // Update properties FIRST
                self.currentUser = appUser
                self.authToken = token
                
                // CRITICAL: Set isAuthenticated LAST - this triggers @Published update
                // Setting it last ensures all related state is ready
                self.isAuthenticated = true
                
                // Save state to UserDefaults
                self.saveAuthState()
                
                print("✅ AuthService: Login success - isAuthenticated = \(self.isAuthenticated), user = \(appUser.email)")
            }
            
            // Send additional update signal to ensure SwiftUI picks it up
            await MainActor.run { [weak self] in
                self?.objectWillChange.send()
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError("Erreur réseau: \(error.localizedDescription)")
        }
    }
    
    func forgotPassword(email: String) async throws {
        // TODO: Implémenter l'appel API réel
        // Pour l'instant, simulation d'un envoi d'email
        
        guard !email.isEmpty else {
            throw APIError("L'email est requis")
        }
        
        // Simuler un délai réseau
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 secondes
        
        // Simuler une réponse
        print("✅ Email de réinitialisation envoyé à: \(email)")
    }
    
    func logout() {
        // Ensure logout happens on main thread for @Published properties
        Task { @MainActor in
            self.isAuthenticated = false
            self.currentUser = nil
            self.authToken = nil
            
            // Clear saved authentication state
            self.clearAuthState()
            
            // Explicitly trigger SwiftUI update
            self.objectWillChange.send()
            print("✅ AuthService: Logout completed - isAuthenticated = false")
        }
    }
    
    // MARK: - Private Methods
    
    private func saveAuthState() {
        UserDefaults.standard.set(isAuthenticated, forKey: "isAuthenticated")
        if let user = currentUser {
            let encoder = JSONEncoder()
            if let data = try? encoder.encode(user) {
                UserDefaults.standard.set(data, forKey: "currentUser")
            }
        }
        if let token = authToken {
            UserDefaults.standard.set(token, forKey: "authToken")
        }
    }
    
    private func loadAuthState() {
        // Load state synchronously but ensure @Published updates happen on main thread
        let savedAuth = UserDefaults.standard.bool(forKey: "isAuthenticated")
        var savedUser: AppUser? = nil
        if let data = UserDefaults.standard.data(forKey: "currentUser") {
            let decoder = JSONDecoder()
            savedUser = try? decoder.decode(AppUser.self, from: data)
        }
        let savedToken = UserDefaults.standard.string(forKey: "authToken")
        
        // Update @Published properties on main thread
        if Thread.isMainThread {
            self.isAuthenticated = savedAuth
            self.currentUser = savedUser
            self.authToken = savedToken
        } else {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.isAuthenticated = savedAuth
                self.currentUser = savedUser
                self.authToken = savedToken
            }
        }
        
        if savedAuth {
            print("✅ AuthService: Restored authentication state - isAuthenticated = true")
        }
    }
    
    private func clearAuthState() {
        UserDefaults.standard.removeObject(forKey: "isAuthenticated")
        UserDefaults.standard.removeObject(forKey: "currentUser")
        UserDefaults.standard.removeObject(forKey: "authToken")
    }
}

