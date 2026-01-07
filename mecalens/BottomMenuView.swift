//
//  BottomMenuView.swift
//  mecaLens1
//

import SwiftUI

struct BottomMenuView: View {
    @Binding var selectedTab: DashboardView.TabItem
    @Binding var showChatbot: Bool
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    
    var body: some View {
        HStack(spacing: 12) {
            tabButton(icon: "house.fill", label: languageManager.localized("home"), tab: .home)
            tabButton(icon: "books.vertical.fill", label: languageManager.localized("bibliotheque_tab"), tab: .biblio)
            tabButton(icon: "gearshape.fill", label: languageManager.localized("reglages"), tab: .settings)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 8)
    }
    
    private func tabButton(icon: String, label: String, tab: DashboardView.TabItem) -> some View {
        Button {
            selectedTab = tab
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))
                Text(label)
                    .font(.caption2)
            }
            .foregroundColor(selectedTab == tab ? theme.primaryColor : theme.textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(selectedTab == tab ? theme.primaryColor.opacity(0.12) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
    
}


