//
//  AddRemindersView.swift
//  mecaLens1
//
//  Vue pour ajouter des rappels/TODO après l'enregistrement d'un véhicule
//

import SwiftUI

struct AddRemindersView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    let vehicleId: UUID
    @ObservedObject var viewModel: MaintenanceViewModel
    
    @State private var reminders: [ReminderTemplate] = [
        ReminderTemplate(type: .oilChange, title: "Vidange à venir", isSelected: false),
        ReminderTemplate(type: .diagnostic, title: "Diagnostic à venir", isSelected: false),
        ReminderTemplate(type: .inspection, title: "Inspection générale", isSelected: false)
    ]
    
    @State private var customReminders: [ReminderTemplate] = []
    @State private var showAddCustom = false
    @State private var customTitle = ""
    @State private var customDescription = ""
    @State private var customType: Reminder.ReminderType = .other
    
    struct ReminderTemplate {
        var type: Reminder.ReminderType
        var title: String
        var description: String?
        var isSelected: Bool
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.surfaceColor
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        headerSection
                            .padding(.top, 20)
                        
                        // Instructions
                        instructionsSection
                            .padding(.horizontal, 20)
                        
                        // Rappels prédéfinis
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Rappels suggérés")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(theme.textPrimary)
                                .padding(.horizontal, 20)
                            
                            LazyVStack(spacing: 12) {
                                ForEach(reminders.indices, id: \.self) { index in
                                    ReminderTemplateCard(
                                        template: $reminders[index],
                                        action: {
                                            reminders[index].isSelected.toggle()
                                        }
                                    )
                                    .environmentObject(theme)
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // Rappels personnalisés
                        if !customReminders.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Rappels personnalisés")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                    .padding(.horizontal, 20)
                                
                                LazyVStack(spacing: 12) {
                                    ForEach(customReminders.indices, id: \.self) { index in
                                        ReminderTemplateCard(
                                            template: $customReminders[index],
                                            action: {
                                                customReminders[index].isSelected.toggle()
                                            },
                                            showDelete: true,
                                            onDelete: {
                                                customReminders.remove(at: index)
                                            }
                                        )
                                        .environmentObject(theme)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        
                        // Bouton ajouter personnalisé
                        addCustomButton
                            .padding(.horizontal, 20)
                        
                        // Bouton terminer
                        finishButton
                            .padding(.horizontal, 20)
                            .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Ajouter des rappels")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Text("Passer")
                            .font(.system(size: 17))
                            .foregroundColor(theme.primaryColor)
                    }
                }
            }
            .sheet(isPresented: $showAddCustom) {
                addCustomReminderSheet
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [theme.primaryColor.opacity(0.2), theme.accentColor.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                
                Image(systemName: "bell.fill")
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [theme.primaryColor, theme.accentColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .imageScale(.large)
            }
            
            Text("Ajouter des rappels")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            Text("Sélectionnez les rappels que vous souhaitez ajouter")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Instructions Section
    private var instructionsSection: some View {
        HStack(spacing: 12) {
            Image(systemName: "info.circle.fill")
                .font(.system(size: 20))
                .foregroundColor(theme.primaryColor)
                .imageScale(.medium)
            
            Text("Vous pourrez cocher ces rappels une fois effectués")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
            
            Spacer()
        }
        .padding(14)
        .background(theme.primaryColor.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Add Custom Button
    private var addCustomButton: some View {
        Button {
            showAddCustom = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(theme.primaryColor)
                    .imageScale(.medium)
                
                Text("Ajouter un rappel personnalisé")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(theme.primaryColor)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(theme.cardColor)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(theme.primaryColor.opacity(0.3), lineWidth: 1.5)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Finish Button
    private var finishButton: some View {
        Button {
            saveReminders()
        } label: {
            HStack {
                Text("Terminer")
                    .font(.system(size: 16, weight: .semibold))
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 18))
                    .imageScale(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(theme.accentGradient)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Add Custom Reminder Sheet
    private var addCustomReminderSheet: some View {
        NavigationStack {
            ZStack {
                theme.surfaceColor
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Titre du rappel *")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(theme.textPrimary)
                            
                            TextField("Ex: Révision des freins", text: $customTitle)
                                .padding(14)
                                .background(theme.cardColor)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(theme.borderColor, lineWidth: 1)
                                )
                                .foregroundColor(theme.textPrimary)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Type")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(theme.textPrimary)
                            
                            Picker("Type", selection: $customType) {
                                ForEach(Reminder.ReminderType.allCases, id: \.self) { type in
                                    Text(type.rawValue).tag(type)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(height: 50)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 12)
                            .background(theme.cardColor)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(theme.borderColor, lineWidth: 1)
                            )
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description (optionnel)")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(theme.textPrimary)
                            
                            TextEditor(text: $customDescription)
                                .frame(minHeight: 100)
                                .padding(8)
                                .background(theme.cardColor)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(theme.borderColor, lineWidth: 1)
                                )
                                .foregroundColor(theme.textPrimary)
                        }
                        
                        Button {
                            if !customTitle.trimmingCharacters(in: .whitespaces).isEmpty {
                                customReminders.append(
                                    ReminderTemplate(
                                        type: customType,
                                        title: customTitle.trimmingCharacters(in: .whitespaces),
                                        description: customDescription.trimmingCharacters(in: .whitespaces).isEmpty ? nil : customDescription.trimmingCharacters(in: .whitespaces),
                                        isSelected: true
                                    )
                                )
                                customTitle = ""
                                customDescription = ""
                                customType = .other
                                showAddCustom = false
                            }
                        } label: {
                            Text("Ajouter")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background {
                                    if customTitle.trimmingCharacters(in: .whitespaces).isEmpty {
                                        Color.gray.opacity(0.5)
                                    } else {
                                        theme.accentGradient
                                    }
                                }
                                .cornerRadius(12)
                        }
                        .disabled(customTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Nouveau rappel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddCustom = false
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(theme.textSecondary)
                            .imageScale(.medium)
                    }
                }
            }
        }
    }
    
    // MARK: - Save Reminders
    private func saveReminders() {
        let selectedReminders = reminders.filter { $0.isSelected } + customReminders.filter { $0.isSelected }
        
        for template in selectedReminders {
            let reminder = Reminder(
                vehicleId: vehicleId,
                title: template.title,
                description: template.description,
                reminderType: template.type
            )
            viewModel.addReminder(reminder)
        }
        
        dismiss()
    }
}

// MARK: - Reminder Template Card
struct ReminderTemplateCard: View {
    @EnvironmentObject var theme: ThemeManager
    @Binding var template: AddRemindersView.ReminderTemplate
    let action: () -> Void
    var showDelete: Bool = false
    var onDelete: (() -> Void)? = nil
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Checkbox
                ZStack {
                    Circle()
                        .fill(template.isSelected ? theme.primaryColor : Color.clear)
                        .frame(width: 24, height: 24)
                        .overlay(
                            Circle()
                                .stroke(template.isSelected ? theme.primaryColor : theme.borderColor, lineWidth: 2)
                        )
                    
                    if template.isSelected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .imageScale(.small)
                    }
                }
                
                // Icon
                ZStack {
                    Circle()
                        .fill(template.type.color.opacity(0.15))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: template.type.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(template.type.color)
                        .imageScale(.medium)
                }
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(template.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.textPrimary)
                        .strikethrough(template.isSelected)
                    
                    if let description = template.description {
                        Text(description)
                            .font(.system(size: 13))
                            .foregroundColor(theme.textSecondary)
                            .lineLimit(2)
                    }
                }
                
                Spacer()
                
                // Delete button
                if showDelete, let onDelete = onDelete {
                    Button(action: onDelete) {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.red)
                            .imageScale(.medium)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(16)
            .background(template.isSelected ? theme.primaryColor.opacity(0.1) : theme.cardColor)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(template.isSelected ? theme.primaryColor.opacity(0.5) : theme.borderColor, lineWidth: template.isSelected ? 2 : 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

