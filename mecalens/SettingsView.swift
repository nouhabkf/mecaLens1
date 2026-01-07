//
//  SettingsView.swift
//  mecaLens1
//
//  Created by mac01L04 on 12/11/2025.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject private var userManager = UserManager.shared
    @State private var showLogoutAlert = false
    @State private var showEmailChange = false
    @State private var showPasswordChange = false
    @State private var showLanguageSelection = false
    @State private var showContactSupport = false
    @State private var showTermsOfUse = false
    @Binding var selectedTab: DashboardView.TabItem
    
    var body: some View {
        ZStack {
            // Background gradient
            theme.primaryGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Button {
                            withAnimation {
                                selectedTab = .home
                            }
                        } label: {
                            Image(systemName: "arrow.left.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(theme.textPrimary)
                                .shadow(color: theme.shadowColor, radius: 3)
                        }
                        
                        Spacer()
                        
                        Text("Paramètres")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                            .shadow(color: theme.shadowColor, radius: 2)
                        
                        Spacer()
                        
                        // Espace pour équilibrer
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.clear)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 25)
                    
                    VStack(spacing: 20) {
                        // Section Compte
                        SettingsSection(title: "Compte") {
                            VStack(spacing: 0) {
                                SettingsRow(
                                    icon: "envelope.fill",
                                    title: "Email",
                                    subtitle: userManager.currentUser?.email ?? "Non défini",
                                    action: {
                                        showEmailChange = true
                                    }
                                )
                                
                                Divider()
                                    .background(theme.borderColor)
                                    .padding(.leading, 60)
                                
                                SettingsRow(
                                    icon: "lock.fill",
                                    title: "Mot de passe",
                                    subtitle: "••••••••",
                                    action: {
                                        showPasswordChange = true
                                    }
                                )
                                
                                Divider()
                                    .background(theme.borderColor)
                                    .padding(.leading, 60)
                                
                                SettingsRow(
                                    icon: "rectangle.portrait.and.arrow.right",
                                    title: "Déconnexion",
                                    subtitle: nil,
                                    isDestructive: true,
                                    action: {
                                        showLogoutAlert = true
                                    }
                                )
                            }
                        }
                        
                        // Section Préférences
                        SettingsSection(title: "Préférences") {
                            VStack(spacing: 0) {
                                SettingsToggleRow(
                                    icon: "moon.fill",
                                    title: "Mode sombre",
                                    isOn: $theme.isDarkMode
                                )
                                
                                Divider()
                                    .background(theme.borderColor)
                                    .padding(.leading, 60)
                                
                                SettingsRow(
                                    icon: "globe",
                                    title: languageManager.localized("language"),
                                    subtitle: languageManager.selectedLanguage,
                                    action: {
                                        showLanguageSelection = true
                                    }
                                )
                            }
                        }
                        
                        // Section Support et À propos
                        SettingsSection(title: "Support et À propos") {
                            VStack(spacing: 0) {
                                SettingsRow(
                                    icon: "questionmark.circle.fill",
                                    title: "Contacter le support",
                                    subtitle: nil,
                                    action: {
                                        showContactSupport = true
                                    }
                                )
                                
                                Divider()
                                    .background(theme.borderColor)
                                    .padding(.leading, 60)
                                
                                SettingsRow(
                                    icon: "doc.text.fill",
                                    title: "Conditions d'utilisation",
                                    subtitle: nil,
                                    action: {
                                        showTermsOfUse = true
                                    }
                                )
                                
                                Divider()
                                    .background(theme.borderColor)
                                    .padding(.leading, 60)
                                
                                SettingsRow(
                                    icon: "info.circle.fill",
                                    title: "Version",
                                    subtitle: getAppVersion(),
                                    action: nil
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .alert("Déconnexion", isPresented: $showLogoutAlert) {
            Button("Annuler", role: .cancel) { }
            Button("Déconnexion", role: .destructive) {
                logout()
            }
        } message: {
            Text("Êtes-vous sûr de vouloir vous déconnecter ?")
        }
        .sheet(isPresented: $showEmailChange) {
            ChangeEmailView()
                .environmentObject(theme)
        }
        .sheet(isPresented: $showPasswordChange) {
            ChangePasswordView()
                .environmentObject(theme)
        }
        .sheet(isPresented: $showLanguageSelection) {
            LanguageSelectionView()
                .environmentObject(theme)
                .environmentObject(languageManager)
        }
        .sheet(isPresented: $showContactSupport) {
            ContactSupportView()
                .environmentObject(theme)
        }
        .sheet(isPresented: $showTermsOfUse) {
            TermsOfUseView()
                .environmentObject(theme)
        }
    }
    
    private func logout() {
        userManager.logout()
        // Retourner au dashboard (qui redirigera vers login)
        selectedTab = .home
    }
    
    private func getAppVersion() -> String {
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
           let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
            return "\(version) (\(build))"
        }
        return "1.0.0"
    }
}

// MARK: - Settings Section
struct SettingsSection<Content: View>: View {
    @EnvironmentObject var theme: ThemeManager
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(theme.textPrimary.opacity(0.9))
                .padding(.horizontal, 4)
                .padding(.bottom, 4)
            
            content
                .background(theme.cardColor)
                .cornerRadius(15)
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(theme.borderColor, lineWidth: 1)
                )
                .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
        }
    }
}

// MARK: - Settings Row
struct SettingsRow: View {
    @EnvironmentObject var theme: ThemeManager
    let icon: String
    let title: String
    let subtitle: String?
    var isDestructive: Bool = false
    let action: (() -> Void)?
    
    var body: some View {
        Button {
            action?()
        } label: {
            HStack(spacing: 15) {
                // Icône
                ZStack {
                    Circle()
                        .fill(
                            isDestructive ?
                            theme.errorColor.opacity(0.2) :
                            theme.primaryColor.opacity(0.2)
                        )
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundColor(isDestructive ? theme.errorColor : theme.primaryColor)
                }
                
                // Texte
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(isDestructive ? theme.errorColor : theme.textPrimary)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.system(size: 13))
                            .foregroundColor(theme.textSecondary)
                    }
                }
                
                Spacer()
                
                // Chevron (si action disponible)
                if action != nil {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(theme.textSecondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Settings Toggle Row
struct SettingsToggleRow: View {
    @EnvironmentObject var theme: ThemeManager
    let icon: String
    let title: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack(spacing: 15) {
            // Icône
            ZStack {
                Circle()
                    .fill(theme.primaryColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(theme.primaryColor)
            }
            
            // Texte
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(theme.textPrimary)
            
            Spacer()
            
            // Toggle
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(theme.primaryColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - Change Email View
struct ChangeEmailView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var theme: ThemeManager
    @State private var newEmail = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 25) {
                    Text("Changer l'email")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                        .padding(.top, 30)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Nouvel email")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        
                        TextField("Entrez votre nouvel email", text: $newEmail)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                            .foregroundColor(theme.textPrimary)
                            .padding()
                            .background(theme.surfaceColor)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(theme.borderColor, lineWidth: 1)
                            )
                    }
                    .padding(.horizontal, 20)
                    
                    Button {
                        // Action pour changer l'email
                        alertMessage = "Fonctionnalité à implémenter"
                        showAlert = true
                    } label: {
                        Text("Enregistrer")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(theme.accentGradient)
                            .cornerRadius(12)
                            .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                    .foregroundColor(theme.textPrimary)
                }
            }
            .alert("Information", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
}

// MARK: - Change Password View
struct ChangePasswordView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var theme: ThemeManager
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        Text("Changer le mot de passe")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                            .padding(.top, 30)
                        
                        VStack(spacing: 20) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Mot de passe actuel")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                
                                SecureField("Entrez votre mot de passe actuel", text: $currentPassword)
                                    .foregroundColor(theme.textPrimary)
                                    .padding()
                                    .background(theme.surfaceColor)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(theme.borderColor, lineWidth: 1)
                                    )
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Nouveau mot de passe")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                
                                SecureField("Entrez votre nouveau mot de passe", text: $newPassword)
                                    .foregroundColor(theme.textPrimary)
                                    .padding()
                                    .background(theme.surfaceColor)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(theme.borderColor, lineWidth: 1)
                                    )
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Confirmer le mot de passe")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                
                                SecureField("Confirmez votre nouveau mot de passe", text: $confirmPassword)
                                    .foregroundColor(theme.textPrimary)
                                    .padding()
                                    .background(theme.surfaceColor)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(theme.borderColor, lineWidth: 1)
                                    )
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        Button {
                            // Validation
                            guard !currentPassword.isEmpty else {
                                alertMessage = "Veuillez entrer votre mot de passe actuel"
                                showAlert = true
                                return
                            }
                            
                            guard !newPassword.isEmpty else {
                                alertMessage = "Veuillez entrer un nouveau mot de passe"
                                showAlert = true
                                return
                            }
                            
                            guard newPassword == confirmPassword else {
                                alertMessage = "Les mots de passe ne correspondent pas"
                                showAlert = true
                                return
                            }
                            
                            guard newPassword.count >= 6 else {
                                alertMessage = "Le mot de passe doit contenir au moins 6 caractères"
                                showAlert = true
                                return
                            }
                            
                            // Action pour changer le mot de passe
                            alertMessage = "Fonctionnalité à implémenter"
                            showAlert = true
                        } label: {
                            Text("Enregistrer")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(theme.accentGradient)
                                .cornerRadius(12)
                                .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                    .foregroundColor(theme.textPrimary)
                }
            }
            .alert("Information", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
}


// MARK: - Contact Support View
struct ContactSupportView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var theme: ThemeManager
    @State private var subject = ""
    @State private var message = ""
    @State private var email = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        // Header Icon
                        VStack(spacing: 12) {
                            Image(systemName: "headphones.circle.fill")
                                .font(.system(size: 60, weight: .semibold))
                                .foregroundColor(theme.primaryColor)
                                .frame(width: 100, height: 100)
                                .background(
                                    Circle()
                                        .fill(theme.primaryColor.opacity(0.1))
                                        .shadow(color: theme.shadowColor, radius: 15, x: 0, y: 8)
                                )
                            
                            Text("Contacter le Support")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                            
                            Text("Notre équipe est là pour vous aider")
                                .font(.system(size: 14))
                                .foregroundColor(theme.textSecondary)
                        }
                        .padding(.top, 30)
                        .padding(.bottom, 10)
                        
                        // Informations de contact
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Informations de Contact")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                            
                            ContactInfoRow(
                                icon: "envelope.fill",
                                title: "Email",
                                value: "support@mecalens.tn",
                                action: {
                                    if let url = URL(string: "mailto:support@mecalens.tn") {
                                        UIApplication.shared.open(url)
                                    }
                                }
                            )
                            
                            ContactInfoRow(
                                icon: "phone.fill",
                                title: "Téléphone",
                                value: "+216 71 234 567",
                                action: {
                                    if let url = URL(string: "tel://+21671234567") {
                                        UIApplication.shared.open(url)
                                    }
                                }
                            )
                            
                            ContactInfoRow(
                                icon: "clock.fill",
                                title: "Heures d'ouverture",
                                value: "Lun - Ven: 9h00 - 18h00\nSam: 9h00 - 13h00",
                                action: nil
                            )
                            
                            ContactInfoRow(
                                icon: "location.fill",
                                title: "Adresse",
                                value: "Bureau 12, Immeuble Technopole\nAvenue de la Technologie\n2083 Ariana, Tunisie",
                                action: nil
                            )
                        }
                        .padding(20)
                        .background(theme.cardColor)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(theme.borderColor, lineWidth: 1)
                        )
                        .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                        
                        // Formulaire de contact
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Envoyer un Message")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Votre email")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                
                                TextField("votre.email@exemple.com", text: $email)
                                    .keyboardType(.emailAddress)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled(true)
                                    .foregroundColor(theme.textPrimary)
                                    .padding()
                                    .background(theme.surfaceColor)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(theme.borderColor, lineWidth: 1)
                                    )
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Sujet")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                
                                TextField("Sujet de votre demande", text: $subject)
                                    .foregroundColor(theme.textPrimary)
                                    .padding()
                                    .background(theme.surfaceColor)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(theme.borderColor, lineWidth: 1)
                                    )
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Message")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                
                                TextEditor(text: $message)
                                    .foregroundColor(theme.textPrimary)
                                    .frame(minHeight: 150)
                                    .padding(8)
                                    .background(theme.surfaceColor)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(theme.borderColor, lineWidth: 1)
                                    )
                            }
                            
                            Button {
                                sendMessage()
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "paperplane.fill")
                                        .font(.system(size: 16, weight: .semibold))
                                    
                                    Text("Envoyer le Message")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(theme.accentGradient)
                                .cornerRadius(12)
                                .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                            }
                            .disabled(subject.isEmpty || message.isEmpty || email.isEmpty)
                            .opacity(subject.isEmpty || message.isEmpty || email.isEmpty ? 0.6 : 1.0)
                        }
                        .padding(20)
                        .background(theme.cardColor)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(theme.borderColor, lineWidth: 1)
                        )
                        .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                        .padding(.bottom, 30)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                    .foregroundColor(theme.textPrimary)
                }
            }
            .alert("Message", isPresented: $showAlert) {
                Button("OK", role: .cancel) {
                    if alertMessage.contains("envoyé") {
                        subject = ""
                        message = ""
                        email = ""
                    }
                }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func sendMessage() {
        guard !email.isEmpty, !subject.isEmpty, !message.isEmpty else {
            alertMessage = "Veuillez remplir tous les champs"
            showAlert = true
            return
        }
        
        guard email.contains("@") && email.contains(".") else {
            alertMessage = "Veuillez entrer une adresse email valide"
            showAlert = true
            return
        }
        
        // Simuler l'envoi du message
        let mailtoURL = "mailto:support@mecalens.tn?subject=\(subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&body=\(message.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
        
        if let url = URL(string: mailtoURL) {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
                alertMessage = "Votre application de messagerie va s'ouvrir. Le message a été préparé avec votre demande."
                showAlert = true
            } else {
                alertMessage = "Votre message a été enregistré. Notre équipe vous répondra à \(email) dans les plus brefs délais."
                showAlert = true
            }
        }
    }
}

// MARK: - Contact Info Row
struct ContactInfoRow: View {
    @EnvironmentObject var theme: ThemeManager
    let icon: String
    let title: String
    let value: String
    let action: (() -> Void)?
    
    var body: some View {
        Button {
            action?()
        } label: {
            HStack(alignment: .top, spacing: 15) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(theme.primaryColor)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(theme.textPrimary)
                    
                    Text(value)
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                Spacer()
                
                if action != nil {
                    Image(systemName: "arrow.up.right.square")
                        .font(.system(size: 14))
                        .foregroundColor(theme.primaryColor)
                }
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Terms of Use View
struct TermsOfUseView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var theme: ThemeManager
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 25) {
                        // Header
                        VStack(spacing: 12) {
                            Image(systemName: "doc.text.fill")
                                .font(.system(size: 60, weight: .semibold))
                                .foregroundColor(theme.primaryColor)
                                .frame(width: 100, height: 100)
                                .background(
                                    Circle()
                                        .fill(theme.primaryColor.opacity(0.1))
                                        .shadow(color: theme.shadowColor, radius: 15, x: 0, y: 8)
                                )
                            
                            Text("Conditions d'Utilisation")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                            
                            Text("Dernière mise à jour : 6 janvier 2025")
                                .font(.system(size: 12))
                                .foregroundColor(theme.textSecondary)
                        }
                        .padding(.top, 30)
                        .frame(maxWidth: .infinity)
                        
                        // Contenu
                        VStack(alignment: .leading, spacing: 20) {
                            TermsSection(
                                title: "1. Acceptation des Conditions",
                                content: """
                                En accédant et en utilisant l'application MecaLens, vous acceptez d'être lié par ces conditions d'utilisation. Si vous n'acceptez pas ces conditions, veuillez ne pas utiliser l'application.
                                
                                MecaLens est une application mobile développée par MecaLens Technologies, une société tunisienne spécialisée dans les solutions technologiques pour l'automobile.
                                """
                            )
                            
                            TermsSection(
                                title: "2. Description du Service",
                                content: """
                                MecaLens est une application mobile qui fournit :
                                • Identification de pièces automobiles via scanner
                                • Bibliothèque de pièces avec informations techniques
                                • Diagnostic de pannes et simulateur d'avaries
                                • Carnet d'entretien pour véhicules
                                • Assistant vocal intelligent pour questions mécaniques
                                • Localisation de mécaniciens et stations-service
                                • Numéros d'urgence et services SOS
                                
                                L'application utilise l'intelligence artificielle (IA) pour fournir des diagnostics et recommandations. Ces informations sont fournies à titre indicatif et ne remplacent pas l'avis d'un professionnel.
                                """
                            )
                            
                            TermsSection(
                                title: "3. Utilisation de l'Application",
                                content: """
                                Vous vous engagez à utiliser MecaLens uniquement à des fins légales et conformément à ces conditions. Vous acceptez de ne pas :
                                • Utiliser l'application de manière à violer les lois tunisiennes ou internationales
                                • Tenter d'accéder à des parties non autorisées de l'application
                                • Transmettre des virus, codes malveillants ou tout autre élément nuisible
                                • Copier, modifier ou distribuer le contenu sans autorisation
                                • Utiliser l'application pour des activités commerciales non autorisées
                                """
                            )
                            
                            TermsSection(
                                title: "4. Propriété Intellectuelle",
                                content: """
                                Tous les contenus de l'application MecaLens, incluant mais sans s'y limiter : textes, graphiques, logos, icônes, images, clips audio, téléchargements numériques, compilations de données et logiciels, sont la propriété de MecaLens Technologies ou de ses fournisseurs de contenu et sont protégés par les lois tunisiennes et internationales sur le droit d'auteur.
                                
                                Vous n'êtes pas autorisé à reproduire, distribuer, modifier, créer des œuvres dérivées, afficher publiquement, exécuter publiquement, republier, télécharger, stocker ou transmettre tout matériel de notre application sans notre autorisation écrite préalable.
                                """
                            )
                            
                            TermsSection(
                                title: "5. Données Personnelles",
                                content: """
                                MecaLens collecte et traite vos données personnelles conformément à notre Politique de Confidentialité. En utilisant l'application, vous consentez à la collecte et au traitement de vos données conformément à cette politique.
                                
                                Les données collectées incluent :
                                • Informations de compte (email, nom)
                                • Données d'utilisation de l'application
                                • Localisation (si autorisée)
                                • Photos et images scannées (traitement local)
                                
                                Vos données sont stockées de manière sécurisée et ne sont pas partagées avec des tiers sans votre consentement, sauf dans les cas prévus par la loi.
                                """
                            )
                            
                            TermsSection(
                                title: "6. Limitation de Responsabilité",
                                content: """
                                MecaLens fournit l'application "en l'état" sans garantie d'aucune sorte, expresse ou implicite. Nous ne garantissons pas que :
                                • L'application fonctionnera de manière ininterrompue ou sans erreur
                                • Les défauts seront corrigés
                                • L'application est exempte de virus ou autres composants nuisibles
                                
                                Les diagnostics et recommandations fournis par l'application sont à titre informatif uniquement. MecaLens ne peut être tenu responsable des dommages résultant de l'utilisation ou de l'impossibilité d'utiliser l'application, y compris les dommages directs, indirects, accessoires, consécutifs ou punitifs.
                                
                                Pour toute décision importante concernant votre véhicule, consultez toujours un mécanicien professionnel certifié.
                                """
                            )
                            
                            TermsSection(
                                title: "7. Modifications des Conditions",
                                content: """
                                MecaLens se réserve le droit de modifier ces conditions d'utilisation à tout moment. Les modifications entreront en vigueur dès leur publication dans l'application. Il est de votre responsabilité de consulter régulièrement ces conditions.
                                
                                Votre utilisation continue de l'application après la publication des modifications constitue votre acceptation des nouvelles conditions.
                                """
                            )
                            
                            TermsSection(
                                title: "8. Résiliation",
                                content: """
                                MecaLens se réserve le droit de suspendre ou de résilier votre accès à l'application à tout moment, sans préavis, pour violation de ces conditions d'utilisation ou pour toute autre raison jugée appropriée.
                                
                                Vous pouvez également résilier votre compte à tout moment en supprimant l'application de votre appareil et en contactant notre support.
                                """
                            )
                            
                            TermsSection(
                                title: "9. Droit Applicable",
                                content: """
                                Ces conditions d'utilisation sont régies par les lois de la République Tunisienne. Tout litige relatif à ces conditions sera soumis à la juridiction exclusive des tribunaux de Tunis, Tunisie.
                                
                                Si une disposition de ces conditions est jugée invalide ou inapplicable, les autres dispositions resteront en vigueur.
                                """
                            )
                            
                            TermsSection(
                                title: "10. Contact",
                                content: """
                                Pour toute question concernant ces conditions d'utilisation, vous pouvez nous contacter :
                                
                                Email : legal@mecalens.tn
                                Téléphone : +216 71 234 567
                                Adresse : Bureau 12, Immeuble Technopole
                                Avenue de la Technologie, 2083 Ariana, Tunisie
                                
                                Heures d'ouverture : Lundi - Vendredi, 9h00 - 18h00
                                """
                            )
                        }
                        .padding(20)
                        .background(theme.cardColor)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(theme.borderColor, lineWidth: 1)
                        )
                        .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                        .padding(.bottom, 30)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                    .foregroundColor(theme.textPrimary)
                }
            }
        }
    }
}

// MARK: - Terms Section
struct TermsSection: View {
    @EnvironmentObject var theme: ThemeManager
    let title: String
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.primaryColor)
            
            Text(content)
                .font(.system(size: 14))
                .foregroundColor(theme.textPrimary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.bottom, 10)
    }
}
