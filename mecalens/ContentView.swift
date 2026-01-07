import SwiftUI

// MARK: - Splash Screen View
struct SplashScreenView: View {
    @EnvironmentObject var theme: ThemeManager
    @State private var isActive = false
    @State private var size = 0.8
    @State private var opacity = 0.5
    
    var body: some View {
        if isActive {
            ContentView()
                .environmentObject(theme)
        } else {
            ZStack {
                // Background gradient
                theme.primaryGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Spacer()
                    
                    // Logo animé
                    Image("Logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 280, height: 280)
                        .scaleEffect(size)
                        .opacity(opacity)
                        .shadow(color: theme.shadowColor, radius: 25, x: 0, y: 12)
                    
                    // Nom de l'app
                    Text("MECAVISION")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                        .opacity(opacity)
                        .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 3)
                    
                    Spacer()
                }
                .onAppear {
                    withAnimation(.easeIn(duration: 1.2)) {
                        self.size = 1.0
                        self.opacity = 1.0
                    }
                }
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    withAnimation {
                        self.isActive = true
                    }
                }
            }
        }
    }
}


// MARK: - Content View (Login Screen)
struct ContentView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var showForgotPassword = false
    @State private var showSignUp = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @FocusState private var focusedField: Field?
    @StateObject private var userManager = UserManager.shared
    @StateObject private var notifStore = NotificationsStore()
    @StateObject private var authService = AuthService.shared
    @State private var forceRefresh = UUID()
    @State private var showDashboard = false
    
    enum Field {
        case email, password
    }
    
    var body: some View {
        Group {
            // Check both authService state and local showDashboard state
            if authService.isAuthenticated || showDashboard {
                DashboardView()
                    .environmentObject(theme)
                    .environmentObject(languageManager)
                    .environmentObject(notifStore)
                    .transition(.opacity)
                    .id(forceRefresh)
            } else {
                loginView
                    .transition(.opacity)
                    .id(forceRefresh)
            }
        }
        .onReceive(authService.$isAuthenticated) { isAuthenticated in
            print("🔄 ContentView: onReceive - isAuthenticated = \(isAuthenticated)")
            Task { @MainActor in
                if isAuthenticated {
                    showDashboard = true
                    forceRefresh = UUID()
                    print("🔄 ContentView: showDashboard = true, forceRefresh triggered")
                } else {
                    showDashboard = false
                }
            }
        }
        .onChange(of: authService.isAuthenticated) { oldValue, newValue in
            print("🔄 ContentView: onChange - isAuthenticated changé de \(oldValue) à \(newValue)")
            Task { @MainActor in
                if newValue {
                    showDashboard = true
                    forceRefresh = UUID()
                    print("🔄 ContentView: onChange - showDashboard = true, navigation devrait se déclencher")
                } else {
                    showDashboard = false
                }
            }
        }
        .onAppear {
            // Vérifier l'état d'authentification au démarrage
            print("🔄 ContentView: onAppear - isAuthenticated = \(authService.isAuthenticated)")
            if authService.isAuthenticated {
                showDashboard = true
                forceRefresh = UUID()
                print("✅ Session restaurée - showDashboard = true")
            }
        }
    }
    
    private var loginView: some View {
        NavigationView {
            ZStack {
                // Background gradient
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        Spacer(minLength: 60)
                        
                        // Logo/App Name
                        VStack(spacing: 15) {
                            Image("Logo")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 150, height: 150)
                                .shadow(color: theme.shadowColor, radius: 15, x: 0, y: 8)
                            
                            Text("MECAVISION")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(theme.textPrimary)
                                .shadow(color: theme.shadowColor, radius: 3, x: 0, y: 2)
                        }
                        .padding(.bottom, 50)
                        
                        // Login Form
                        VStack(spacing: 20) {
                            // Email Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text(languageManager.localized("email_label"))
                                    .foregroundColor(theme.textPrimary)
                                    .fontWeight(.semibold)
                                
                                HStack(spacing: 12) {
                                    Image(systemName: "envelope.fill")
                                        .foregroundColor(theme.textSecondary)
                                        .frame(width: 20)
                                    
                                    TextField(languageManager.localized("enter_email"), text: $email)
                                        .focused($focusedField, equals: .email)
                                        .keyboardType(.emailAddress)
                                        .textInputAutocapitalization(.never)
                                        .autocorrectionDisabled(true)
                                        .submitLabel(.next)
                                        .foregroundColor(theme.textPrimary)
                                        .onSubmit {
                                            focusedField = .password
                                        }
                                }
                                .padding()
                                .background(theme.surfaceColor)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(theme.borderColor, lineWidth: 1)
                                )
                                .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
                            }
                            
                            // Password Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text(languageManager.localized("password_label"))
                                    .foregroundColor(theme.textPrimary)
                                    .fontWeight(.semibold)
                                
                                HStack(spacing: 12) {
                                    Image(systemName: "lock.fill")
                                        .foregroundColor(theme.textSecondary)
                                        .frame(width: 20)
                                    
                                    if showPassword {
                                        TextField(languageManager.localized("enter_password"), text: $password)
                                            .focused($focusedField, equals: .password)
                                            .autocorrectionDisabled(true)
                                            .textInputAutocapitalization(.never)
                                            .submitLabel(.done)
                                            .foregroundColor(theme.textPrimary)
                                            .onSubmit {
                                                Task {
                                                    await loginAction()
                                                }
                                            }
                                    } else {
                                        SecureField(languageManager.localized("enter_password"), text: $password)
                                            .focused($focusedField, equals: .password)
                                            .foregroundColor(theme.textPrimary)
                                            .submitLabel(.done)
                                            .onSubmit {
                                                Task {
                                                    await loginAction()
                                                }
                                            }
                                    }
                                    
                                    Button {
                                        showPassword.toggle()
                                    } label: {
                                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                            .foregroundColor(theme.textSecondary)
                                    }
                                }
                                .padding()
                                .background(theme.surfaceColor)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(theme.borderColor, lineWidth: 1)
                                )
                                .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
                            }
                            
                            // Forgot Password Button
                            HStack {
                                Spacer()
                                Button {
                                    showForgotPassword = true
                                } label: {
                                    Text(languageManager.localized("forgot_password"))
                                        .font(.subheadline)
                                        .foregroundColor(theme.primaryColor)
                                        .underline()
                                }
                            }
                            .padding(.top, -10)
                            
                            // Login Button
                            Button {
                                focusedField = nil
                                Task {
                                    await loginAction()
                                }
                            } label: {
                                HStack {
                                    if userManager.isLoading {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    }
                                    Text(userManager.isLoading ? languageManager.localized("logging_in") : languageManager.localized("login"))
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(theme.accentGradient)
                                .cornerRadius(12)
                                .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                            }
                            .disabled(userManager.isLoading)
                            .opacity(userManager.isLoading ? 0.6 : 1.0)
                            .padding(.top, 20)
                            
                            // Sign Up Section
                            HStack {
                                Text(languageManager.localized("no_account"))
                                    .foregroundColor(theme.textPrimary)
                                
                                Button {
                                    showSignUp = true
                                } label: {
                                    Text(languageManager.localized("sign_up"))
                                        .fontWeight(.bold)
                                        .foregroundColor(theme.primaryColor)
                                        .underline()
                                }
                            }
                            .padding(.top, 10)
                        }
                        .padding(.horizontal, 30)
                        
                        Spacer(minLength: 60)
                    }
                }
            }
            .onTapGesture {
                focusedField = nil
            }
            .sheet(isPresented: $showForgotPassword) {
                ForgotPasswordView()
                    .environmentObject(theme)
            }
            .sheet(isPresented: $showSignUp) {
                SignUpView()
                    .environmentObject(theme)
            }
            .alert(languageManager.localized("login"), isPresented: $showAlert) {
                Button("OK", role: .cancel) {
                    // Ne rien faire - l'alerte n'est affichée que pour les erreurs
                }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func loginAction() async {
        guard !email.isEmpty else {
            await MainActor.run {
                alertMessage = languageManager.localized("enter_email_error")
                showAlert = true
            }
            return
        }
        
        guard !password.isEmpty else {
            await MainActor.run {
                alertMessage = languageManager.localized("enter_password_error")
                showAlert = true
            }
            return
        }
        
        // Validate with backend - this will set authService.isAuthenticated = true on success
        let success = await userManager.authenticate(email: email, password: password)
        
        // Ensure UI updates happen on main thread
        await MainActor.run {
            if success {
                // Verify state is correctly set
                guard authService.isAuthenticated else {
                    print("⚠️ WARNING: Login reported success but isAuthenticated is false")
                    alertMessage = "Erreur: État d'authentification incohérent"
                    showAlert = true
                    return
                }
                
                print("✅ Login successful - isAuthenticated = \(authService.isAuthenticated)")
                
                // CRITICAL: Set showDashboard to trigger navigation
                showDashboard = true
                
                // Clear any error alerts
                showAlert = false
                
                // Force view refresh to trigger navigation
                forceRefresh = UUID()
                
                print("✅ Login action complete - showDashboard = \(showDashboard), should navigate to Dashboard NOW")
            } else {
                // ERROR: Show error alert, stay on login screen
                showDashboard = false
                alertMessage = userManager.errorMessage ?? "❌ \(languageManager.localized("login_error"))"
                showAlert = true
                print("❌ Login failed: \(alertMessage)")
            }
        }
    }

}



