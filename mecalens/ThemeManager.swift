//
//  ThemeManager.swift
//  mecaLens1
//
//  Created for professional mechanical app design
//

import SwiftUI

// MARK: - Theme Manager
class ThemeManager: ObservableObject {
    @AppStorage("isDarkMode") var isDarkMode: Bool = false
    
    static let shared = ThemeManager()
    
    private init() {}
    
    // MARK: - Mechanical Theme Colors
    
    // Primary colors - Professional violet
    var primaryColor: Color {
        isDarkMode ? Color(red: 0.7, green: 0.5, blue: 0.9) : Color(red: 0.6, green: 0.4, blue: 0.8)
    }
    
    var primaryDark: Color {
        isDarkMode ? Color(red: 0.55, green: 0.35, blue: 0.75) : Color(red: 0.5, green: 0.3, blue: 0.7)
    }
    
    var primaryLight: Color {
        isDarkMode ? Color(red: 0.8, green: 0.65, blue: 0.95) : Color(red: 0.75, green: 0.6, blue: 0.95)
    }
    
    // Secondary colors - Steel gray
    var secondaryColor: Color {
        isDarkMode ? Color(red: 0.4, green: 0.4, blue: 0.45) : Color(red: 0.5, green: 0.5, blue: 0.55)
    }
    
    // Background colors
    var backgroundColor: Color {
        isDarkMode ? Color(red: 0.12, green: 0.12, blue: 0.15) : Color(red: 0.95, green: 0.95, blue: 0.97)
    }
    
    var surfaceColor: Color {
        isDarkMode ? Color(red: 0.18, green: 0.18, blue: 0.22) : Color.white
    }
    
    var cardColor: Color {
        isDarkMode ? Color(red: 0.22, green: 0.22, blue: 0.26) : Color.white
    }
    
    // Text colors
    var textPrimary: Color {
        isDarkMode ? Color.white : Color(red: 0.1, green: 0.1, blue: 0.15)
    }
    
    var textSecondary: Color {
        isDarkMode ? Color(red: 0.7, green: 0.7, blue: 0.75) : Color(red: 0.4, green: 0.4, blue: 0.45)
    }
    
    // Accent colors
    var accentColor: Color {
        isDarkMode ? Color(red: 0.2, green: 0.6, blue: 0.9) : Color(red: 0.1, green: 0.5, blue: 0.8)
    }
    
    var successColor: Color {
        isDarkMode ? Color(red: 0.2, green: 0.7, blue: 0.4) : Color(red: 0.1, green: 0.6, blue: 0.3)
    }
    
    var warningColor: Color {
        isDarkMode ? Color(red: 0.95, green: 0.6, blue: 0.2) : Color(red: 0.9, green: 0.55, blue: 0.15)
    }
    
    var errorColor: Color {
        isDarkMode ? Color(red: 0.9, green: 0.3, blue: 0.3) : Color(red: 0.85, green: 0.25, blue: 0.25)
    }
    
    // Gradient backgrounds
    var primaryGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [
                isDarkMode ? Color(red: 0.2, green: 0.2, blue: 0.25) : Color(red: 0.9, green: 0.9, blue: 0.92),
                isDarkMode ? Color(red: 0.15, green: 0.15, blue: 0.18) : Color(red: 0.85, green: 0.85, blue: 0.88)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    var accentGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [
                primaryColor,
                primaryDark
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    // Border colors
    var borderColor: Color {
        isDarkMode ? Color(red: 0.3, green: 0.3, blue: 0.35) : Color(red: 0.85, green: 0.85, blue: 0.9)
    }
    
    // Shadow colors
    var shadowColor: Color {
        isDarkMode ? Color.black.opacity(0.5) : Color.black.opacity(0.15)
    }
}

// MARK: - Environment Key
struct ThemeManagerKey: EnvironmentKey {
    static let defaultValue = ThemeManager.shared
}

extension EnvironmentValues {
    var theme: ThemeManager {
        get { self[ThemeManagerKey.self] }
        set { self[ThemeManagerKey.self] = newValue }
    }
}

