//
//  VehicleDetailView.swift
//  mecaLens1
//
//  Vue de détail d'un véhicule avec journal chronologique
//

import SwiftUI

struct VehicleDetailView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    let vehicle: Vehicle
    @ObservedObject var viewModel: MaintenanceViewModel
    
    @State private var showAddEntry = false
    @State private var selectedEntry: MaintenanceEntry?
    @State private var filterType: EntryType?
    @State private var filterStatus: EntryStatus?
    @State private var showAddReminder = false
    
    var entries: [MaintenanceEntry] {
        var filtered = viewModel.getEntries(for: vehicle.id)
        
        if let type = filterType {
            filtered = filtered.filter { $0.entryType == type }
        }
        
        if let status = filterStatus {
            filtered = filtered.filter { $0.status == status }
        }
        
        return filtered
    }
    
    var activeEntries: [MaintenanceEntry] {
        viewModel.getEntriesByStatus(for: vehicle.id, status: .active)
    }
    
    var activeReminders: [Reminder] {
        viewModel.getActiveReminders(for: vehicle.id)
    }
    
    var completedReminders: [Reminder] {
        viewModel.getCompletedReminders(for: vehicle.id)
    }
    
    var inconsistencies: [String] {
        viewModel.checkInconsistencies(for: vehicle.id)
    }
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    headerView
                    
                    // Alertes incohérences (discrètes)
                    if !inconsistencies.isEmpty {
                        InconsistencyAlertView(inconsistencies: inconsistencies)
                            .environmentObject(theme)
                    }
                    
                    // Section Rappels/TODO
                    remindersSection
                    
                    // Section "À surveiller"
                    if !activeEntries.isEmpty {
                        activeEntriesSection
                    }
                    
                    // Filtres
                    filtersSection
                    
                    // Journal chronologique
                    journalSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
        .navigationTitle("Détail véhicule")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Retour")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .foregroundColor(theme.primaryColor)
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack(spacing: 16) {
                    Button {
                        if let pdfURL = viewModel.exportPDF(for: vehicle) {
                            let activityVC = UIActivityViewController(activityItems: [pdfURL], applicationActivities: nil)
                            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                               let rootVC = windowScene.windows.first?.rootViewController {
                                rootVC.present(activityVC, animated: true)
                            }
                        }
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 20))
                            .foregroundColor(theme.primaryColor)
                    }
                    
                    HStack(spacing: 12) {
                        Button {
                            showAddReminder = true
                        } label: {
                            Image(systemName: "bell.badge.fill")
                                .font(.system(size: 20))
                                .foregroundColor(theme.primaryColor)
                                .imageScale(.medium)
                        }
                        
                        Button {
                            showAddEntry = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(theme.primaryColor)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showAddEntry) {
            AddEntryView(vehicle: vehicle, viewModel: viewModel)
                .environmentObject(theme)
                .environmentObject(languageManager)
        }
        .sheet(item: $selectedEntry) { entry in
            EntryDetailView(entry: entry, vehicle: vehicle, viewModel: viewModel)
                .environmentObject(theme)
                .environmentObject(languageManager)
        }
        .sheet(isPresented: $showAddReminder) {
            AddRemindersView(vehicleId: vehicle.id, viewModel: viewModel)
                .environmentObject(theme)
                .environmentObject(languageManager)
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        VStack(spacing: 16) {
            if let photo = vehicle.photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(theme.primaryColor.opacity(0.2))
                        .frame(height: 180)
                    
                    Image(systemName: "car.fill")
                        .font(.system(size: 60))
                        .foregroundColor(theme.primaryColor)
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(vehicle.displayName)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                HStack(spacing: 16) {
                    if let engine = vehicle.engineType {
                        Label(engine, systemImage: "engine.fill")
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                    }
                    
                    Label("\(vehicle.currentMileage) km", systemImage: "gauge")
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                    
                    if let plate = vehicle.licensePlate {
                        Text(plate)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(theme.primaryColor)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.top, 10)
    }
    
    // MARK: - Reminders Section
    private var remindersSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "checklist")
                    .font(.system(size: 20))
                    .foregroundColor(theme.primaryColor)
                    .imageScale(.medium)
                
                Text("Rappels")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                Spacer()
                
                if !activeReminders.isEmpty {
                    Text("\(activeReminders.count)")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.primaryColor)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(theme.primaryColor.opacity(0.15))
                        .cornerRadius(12)
                }
            }
            
            // Active Reminders
            if activeReminders.isEmpty && completedReminders.isEmpty {
                emptyRemindersView
            } else {
                if !activeReminders.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("À faire")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        
                        ForEach(activeReminders) { reminder in
                            ReminderRow(reminder: reminder, viewModel: viewModel)
                                .environmentObject(theme)
                        }
                    }
                }
                
                // Completed Reminders
                if !completedReminders.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Terminé")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(theme.textSecondary)
                            .padding(.top, 8)
                        
                        ForEach(completedReminders) { reminder in
                            ReminderRow(reminder: reminder, viewModel: viewModel)
                                .environmentObject(theme)
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(theme.borderColor.opacity(0.5), lineWidth: 1.5)
        )
        .shadow(color: theme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Empty Reminders View
    private var emptyRemindersView: some View {
        VStack(spacing: 12) {
            Image(systemName: "checklist")
                .font(.system(size: 40))
                .foregroundColor(theme.textSecondary.opacity(0.5))
                .imageScale(.large)
            
            Text("Aucun rappel")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(theme.textPrimary)
            
            Text("Ajoutez des rappels pour suivre vos tâches d'entretien")
                .font(.system(size: 13))
                .foregroundColor(theme.textSecondary)
                .multilineTextAlignment(.center)
            
            Button {
                showAddReminder = true
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Ajouter un rappel")
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(theme.primaryColor)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(theme.primaryColor.opacity(0.1))
                .cornerRadius(8)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }
    
    // MARK: - Active Entries Section
    private var activeEntriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "bell.fill")
                    .font(.system(size: 18))
                    .foregroundColor(theme.primaryColor)
                
                Text("À surveiller")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                Spacer()
                
                Text("\(activeEntries.count)")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.primaryColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(theme.primaryColor.opacity(0.15))
                    .cornerRadius(12)
            }
            
            ForEach(activeEntries.prefix(3)) { entry in
                EntryCard(entry: entry, vehicle: vehicle)
                    .environmentObject(theme)
                    .onTapGesture {
                        selectedEntry = entry
                    }
            }
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(theme.primaryColor.opacity(0.2), lineWidth: 1.5)
        )
        .shadow(color: theme.shadowColor, radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Filters
    private var filtersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Filtres")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    FilterChip(
                        title: "Tous",
                        isSelected: filterType == nil && filterStatus == nil,
                        action: {
                            filterType = nil
                            filterStatus = nil
                        }
                    )
                    
                    ForEach(EntryType.allCases, id: \.self) { type in
                        FilterChip(
                            title: type.rawValue,
                            icon: type.icon,
                            isSelected: filterType == type,
                            action: {
                                filterType = filterType == type ? nil : type
                            }
                        )
                    }
                    
                    ForEach([EntryStatus.active, EntryStatus.completed], id: \.self) { status in
                        FilterChip(
                            title: status.rawValue,
                            icon: status.icon,
                            isSelected: filterStatus == status,
                            action: {
                                filterStatus = filterStatus == status ? nil : status
                            }
                        )
                    }
                }
            }
        }
    }
    
    // MARK: - Journal Section
    private var journalSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "book.fill")
                    .font(.system(size: 20))
                    .foregroundColor(theme.primaryColor)
                
                Text("Journal d'entretien")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                Spacer()
                
                Text("\(entries.count) entrée\(entries.count > 1 ? "s" : "")")
                    .font(.system(size: 14))
                    .foregroundColor(theme.textSecondary)
            }
            
            if entries.isEmpty {
                emptyJournalView
            } else {
                TimelineView(entries: entries, vehicle: vehicle, viewModel: viewModel)
                    .environmentObject(theme)
            }
        }
    }
    
    // MARK: - Empty Journal
    private var emptyJournalView: some View {
        VStack(spacing: 20) {
            Image(systemName: "book.closed.fill")
                .font(.system(size: 50))
                .foregroundColor(theme.textSecondary.opacity(0.5))
            
            Text("Journal vide")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            Text("Ajoutez votre première entrée pour commencer votre carnet d'entretien")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
                .multilineTextAlignment(.center)
            
            Button {
                showAddEntry = true
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Ajouter une entrée")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(theme.accentGradient)
                .cornerRadius(12)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

// MARK: - Entry Card
struct EntryCard: View {
    @EnvironmentObject var theme: ThemeManager
    let entry: MaintenanceEntry
    let vehicle: Vehicle
    
    var body: some View {
        HStack(spacing: 12) {
            // Type Icon
            ZStack {
                Circle()
                    .fill(entry.entryType.color.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: entry.entryType.icon)
                    .font(.system(size: 20))
                    .foregroundColor(entry.entryType.color)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                    .lineLimit(1)
                
                HStack(spacing: 12) {
                    Label(formatDate(entry.date), systemImage: "calendar")
                        .font(.system(size: 12))
                        .foregroundColor(theme.textSecondary)
                    
                    Label("\(entry.mileage) km", systemImage: "gauge")
                        .font(.system(size: 12))
                        .foregroundColor(theme.textSecondary)
                }
                
                if !entry.notes.isEmpty {
                    Text(entry.notes)
                        .font(.system(size: 13))
                        .foregroundColor(theme.textSecondary)
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            // Status
            Image(systemName: entry.status.icon)
                .font(.system(size: 18))
                .foregroundColor(entry.status.color)
        }
        .padding(16)
        .background(theme.surfaceColor)
        .cornerRadius(12)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

// MARK: - Timeline View
struct TimelineView: View {
    @EnvironmentObject var theme: ThemeManager
    let entries: [MaintenanceEntry]
    let vehicle: Vehicle
    @ObservedObject var viewModel: MaintenanceViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                TimelineEntryRow(
                    entry: entry,
                    vehicle: vehicle,
                    isLast: index == entries.count - 1,
                    viewModel: viewModel
                )
                .environmentObject(theme)
            }
        }
    }
}

// MARK: - Timeline Entry Row
struct TimelineEntryRow: View {
    @EnvironmentObject var theme: ThemeManager
    let entry: MaintenanceEntry
    let vehicle: Vehicle
    let isLast: Bool
    @ObservedObject var viewModel: MaintenanceViewModel
    @State private var showDetail = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Timeline line
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(entry.entryType.color)
                        .frame(width: 16, height: 16)
                    
                    Circle()
                        .fill(theme.cardColor)
                        .frame(width: 10, height: 10)
                }
                
                if !isLast {
                    Rectangle()
                        .fill(theme.borderColor.opacity(0.3))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
            }
            .frame(width: 16)
            
            // Entry content
            Button {
                showDetail = true
            } label: {
                VStack(alignment: .leading, spacing: 12) {
                    // Header
                    HStack {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(entry.entryType.color.opacity(0.15))
                                .frame(width: 36, height: 36)
                            
                            Image(systemName: entry.entryType.icon)
                                .font(.system(size: 16))
                                .foregroundColor(entry.entryType.color)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.title)
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                            
                            HStack(spacing: 12) {
                                Text(formatDate(entry.date))
                                    .font(.system(size: 13))
                                    .foregroundColor(theme.textSecondary)
                                
                                Text("•")
                                    .foregroundColor(theme.textSecondary)
                                
                                Text("\(entry.mileage) km")
                                    .font(.system(size: 13))
                                    .foregroundColor(theme.textSecondary)
                            }
                        }
                        
                        Spacer()
                        
                        // Status badge
                        HStack(spacing: 4) {
                            Image(systemName: entry.status.icon)
                                .font(.system(size: 12))
                            Text(entry.status.rawValue)
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundColor(entry.status.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(entry.status.color.opacity(0.15))
                        .cornerRadius(8)
                    }
                    
                    // Notes
                    if !entry.notes.isEmpty {
                        Text(entry.notes)
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                            .lineLimit(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    // Photos preview
                    if !entry.photos.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(0..<min(entry.photos.count, 3), id: \.self) { index in
                                    if let image = UIImage(data: entry.photos[index]) {
                                        Image(uiImage: image)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 60, height: 60)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                    }
                                }
                                
                                if entry.photos.count > 3 {
                                    Text("+\(entry.photos.count - 3)")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(theme.textSecondary)
                                        .frame(width: 60, height: 60)
                                        .background(theme.surfaceColor)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                    
                    // Cost & Mechanic
                    if entry.cost != nil || entry.mechanicName != nil {
                        HStack(spacing: 12) {
                            if let cost = entry.cost {
                                Label("\(String(format: "%.2f", cost)) TND", systemImage: "creditcard.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(theme.textSecondary)
                            }
                            
                            if let mechanic = entry.mechanicName {
                                Label(mechanic, systemImage: "wrench.and.screwdriver.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(theme.textSecondary)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(theme.cardColor)
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(entry.entryType.color.opacity(0.2), lineWidth: 1.5)
                )
                .shadow(color: theme.shadowColor, radius: 6, x: 0, y: 3)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .sheet(isPresented: $showDetail) {
            EntryDetailView(entry: entry, vehicle: vehicle, viewModel: viewModel)
                .environmentObject(theme)
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: date)
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    @EnvironmentObject var theme: ThemeManager
    let title: String
    var icon: String? = nil
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 12))
                }
                
                Text(title)
                    .font(.system(size: 14, weight: .medium))
            }
            .foregroundColor(isSelected ? .white : theme.textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                isSelected ? theme.primaryColor : theme.surfaceColor
            )
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? theme.primaryColor : theme.borderColor, lineWidth: 1)
            )
        }
    }
}

// MARK: - Inconsistency Alert
struct InconsistencyAlertView: View {
    @EnvironmentObject var theme: ThemeManager
    let inconsistencies: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 18))
                    .foregroundColor(theme.warningColor)
                
                Text("Vérifications suggérées")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
            }
            
            ForEach(inconsistencies, id: \.self) { inconsistency in
                Text("• \(inconsistency)")
                    .font(.system(size: 13))
                    .foregroundColor(theme.textSecondary)
            }
        }
        .padding(16)
        .background(theme.warningColor.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(theme.warningColor.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Reminder Row
struct ReminderRow: View {
    @EnvironmentObject var theme: ThemeManager
    let reminder: Reminder
    @ObservedObject var viewModel: MaintenanceViewModel
    
    var body: some View {
        HStack(spacing: 16) {
            // Checkbox
            Button {
                viewModel.toggleReminder(reminder)
            } label: {
                ZStack {
                    Circle()
                        .fill(reminder.isCompleted ? theme.primaryColor : Color.clear)
                        .frame(width: 28, height: 28)
                        .overlay(
                            Circle()
                                .stroke(reminder.isCompleted ? theme.primaryColor : theme.borderColor, lineWidth: 2.5)
                        )
                    
                    if reminder.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .imageScale(.small)
                    }
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            // Icon
            ZStack {
                Circle()
                    .fill(reminder.reminderType.color.opacity(0.15))
                    .frame(width: 40, height: 40)
                
                Image(systemName: reminder.reminderType.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(reminder.reminderType.color)
                    .imageScale(.medium)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                    .strikethrough(reminder.isCompleted)
                
                if let description = reminder.description {
                    Text(description)
                        .font(.system(size: 13))
                        .foregroundColor(theme.textSecondary)
                        .lineLimit(2)
                }
                
                if reminder.isCompleted, let completedAt = reminder.completedAt {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 11))
                            .foregroundColor(.green)
                            .imageScale(.small)
                        
                        Text("Terminé le \(formatDate(completedAt))")
                            .font(.system(size: 11))
                            .foregroundColor(.green)
                    }
                }
            }
            
            Spacer()
        }
        .padding(14)
        .background(reminder.isCompleted ? theme.surfaceColor.opacity(0.5) : theme.surfaceColor)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(reminder.isCompleted ? Color.green.opacity(0.3) : theme.borderColor, lineWidth: 1)
        )
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: date)
    }
}
