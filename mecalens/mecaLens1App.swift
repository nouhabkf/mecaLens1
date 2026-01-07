//
//  mecaLens1App.swift
//  mecaLens1
//
//  Created by mac01L04 on 12/11/2025.
//

import SwiftUI

@main
struct mecaLens1App: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var theme = ThemeManager.shared
    @StateObject private var languageManager = LanguageManager.shared

    var body: some Scene {
        WindowGroup {
            SplashScreenView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(theme)
                .environmentObject(languageManager)
                .preferredColorScheme(theme.isDarkMode ? .dark : .light)
                .environment(\.layoutDirection, languageManager.layoutDirection)
                .id(languageManager.selectedLanguage) // Force refresh when language changes
        }
    }
}
