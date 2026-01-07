//
//  EntryDetailView.swift
//  mecaLens1
//
//  Vue de détail d'une entrée avec suggestions IA
//

import SwiftUI

struct EntryDetailView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @State var entry: MaintenanceEntry
    let vehicle: Vehicle
    @ObservedObject var viewModel: MaintenanceViewModel
    
    @State private var showSuggestions = false
    @State private var isLoadingSuggestions = false
    @State private var aiSuggestions: AISuggestions?
    @State private var showEdit = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        entryHeader
                        
                        // Main Content
                        entryContent
                        
                        // AI Suggestions (discrètes, non imposées)
                        if let suggestions = aiSuggestions {
                            aiSuggestionsSection(suggestions)
                        }
                        
                        // Actions
                        actionsSection
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Détail")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Fermer") {
                        dismiss()
                    }
                    .foregroundColor(theme.primaryColor)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showEdit = true
                    } label: {
                        Image(systemName: "pencil")
                            .foregroundColor(theme.primaryColor)
                    }
                }
            }
            .task {
                if entry.aiSuggestions == nil && entry.entryType == .observation || entry.entryType == .diagnostic {
                    await loadSuggestions()
                } else {
                    aiSuggestions = entry.aiSuggestions
                }
            }
            .sheet(isPresented: $showEdit) {
                EditEntryView(entry: entry, vehicle: vehicle, viewModel: viewModel)
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
        }
    }
    
    // MARK: - Entry Header
    private var entryHeader: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                ZStack {
                    Circle()
                        .fill(entry.entryType.color.opacity(0.15))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: entry.entryType.icon)
                        .font(.system(size: 28))
                        .foregroundColor(entry.entryType.color)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(entry.title)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    HStack(spacing: 16) {
                        Label(formatDate(entry.date), systemImage: "calendar")
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                        
                        Label("\(entry.mileage) km", systemImage: "gauge")
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                    }
                }
                
                Spacer()
            }
            
            // Status
            HStack {
                Image(systemName: entry.status.icon)
                    .font(.system(size: 14))
                Text(entry.status.rawValue)
                    .font(.system(size: 14, weight: .medium))
            }
            .foregroundColor(entry.status.color)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(entry.status.color.opacity(0.15))
            .cornerRadius(8)
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(20)
        .shadow(color: theme.shadowColor, radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Entry Content
    private var entryContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Notes
            if !entry.notes.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Notes")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Text(entry.notes)
                        .font(.system(size: 15))
                        .foregroundColor(theme.textSecondary)
                        .lineSpacing(6)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.cardColor)
                .cornerRadius(16)
            }
            
            // Photos
            if !entry.photos.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Photos")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(0..<entry.photos.count, id: \.self) { index in
                                if let image = UIImage(data: entry.photos[index]) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 200, height: 200)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    }
                }
                .padding(20)
                .background(theme.cardColor)
                .cornerRadius(16)
            }
            
            // Cost & Mechanic
            if entry.cost != nil || entry.mechanicName != nil {
                HStack(spacing: 20) {
                    if let cost = entry.cost {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Coût")
                                .font(.system(size: 12))
                                .foregroundColor(theme.textSecondary)
                            Text("\(String(format: "%.2f", cost)) TND")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                        }
                    }
                    
                    if let mechanic = entry.mechanicName {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Garage")
                                .font(.system(size: 12))
                                .foregroundColor(theme.textSecondary)
                            Text(mechanic)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(theme.textPrimary)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(theme.cardColor)
                .cornerRadius(16)
            }
        }
    }
    
    // MARK: - AI Suggestions Section
    private func aiSuggestionsSection(_ suggestions: AISuggestions) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "sparkles")
                    .font(.system(size: 18))
                    .foregroundColor(theme.primaryColor)
                
                Text("Suggestions d'assistance")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                Spacer()
                
                Text("(Non imposées)")
                    .font(.system(size: 12))
                    .foregroundColor(theme.textSecondary)
            }
            
            // Possible Causes
            if !suggestions.possibleCauses.isEmpty {
                SuggestionCard(
                    title: "Hypothèses possibles",
                    icon: "lightbulb.fill",
                    items: suggestions.possibleCauses
                )
            }
            
            // Questions to Ask
            if !suggestions.questionsToAsk.isEmpty {
                SuggestionCard(
                    title: "Questions à se poser",
                    icon: "questionmark.circle.fill",
                    items: suggestions.questionsToAsk
                )
            }
            
            // Things to Check
            if !suggestions.thingsToCheck.isEmpty {
                SuggestionCard(
                    title: "Éléments à vérifier",
                    icon: "checklist",
                    items: suggestions.thingsToCheck
                )
            }
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(theme.primaryColor.opacity(0.2), lineWidth: 1.5)
        )
    }
    
    // MARK: - Actions
    private var actionsSection: some View {
        VStack(spacing: 12) {
            if entry.aiSuggestions == nil && (entry.entryType == .observation || entry.entryType == .diagnostic) {
                Button {
                    Task {
                        await loadSuggestions()
                    }
                } label: {
                    HStack {
                        if isLoadingSuggestions {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Image(systemName: "sparkles")
                        }
                        Text("Obtenir des suggestions")
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(theme.primaryColor)
                    .cornerRadius(12)
                }
                .disabled(isLoadingSuggestions)
            }
            
            Button(role: .destructive) {
                viewModel.deleteEntry(entry)
                dismiss()
            } label: {
                HStack {
                    Image(systemName: "trash.fill")
                    Text("Supprimer")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(theme.errorColor)
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Load Suggestions
    private func loadSuggestions() async {
        isLoadingSuggestions = true
        aiSuggestions = await viewModel.requestSuggestions(for: entry)
        
        // Sauvegarder les suggestions dans l'entrée
        if let suggestions = aiSuggestions {
            entry.aiSuggestions = suggestions
            viewModel.updateEntry(entry)
        }
        
        isLoadingSuggestions = false
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: date)
    }
}

// MARK: - Suggestion Card
struct SuggestionCard: View {
    @EnvironmentObject var theme: ThemeManager
    let title: String
    let icon: String
    let items: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(theme.primaryColor)
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .top, spacing: 10) {
                        Circle()
                            .fill(theme.primaryColor.opacity(0.3))
                            .frame(width: 6, height: 6)
                            .padding(.top, 6)
                        
                        Text(item)
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding(16)
        .background(theme.surfaceColor)
        .cornerRadius(12)
    }
}

// MARK: - Edit Entry View
struct EditEntryView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    let entry: MaintenanceEntry
    let vehicle: Vehicle
    @ObservedObject var viewModel: MaintenanceViewModel
    
    @State private var title: String
    @State private var notes: String
    @State private var status: EntryStatus
    @State private var date: Date
    @State private var mileage: String
    
    init(entry: MaintenanceEntry, vehicle: Vehicle, viewModel: MaintenanceViewModel) {
        self.entry = entry
        self.vehicle = vehicle
        self.viewModel = viewModel
        _title = State(initialValue: entry.title)
        _notes = State(initialValue: entry.notes)
        _status = State(initialValue: entry.status)
        _date = State(initialValue: entry.date)
        _mileage = State(initialValue: "\(entry.mileage)")
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Titre")
                                .font(.system(size: 16, weight: .semibold))
                            TextField("", text: $title)
                                .padding(16)
                                .background(theme.cardColor)
                                .cornerRadius(12)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Notes")
                                .font(.system(size: 16, weight: .semibold))
                            TextEditor(text: $notes)
                                .frame(minHeight: 150)
                                .padding(12)
                                .background(theme.cardColor)
                                .cornerRadius(12)
                        }
                        
                        Picker("Statut", selection: $status) {
                            ForEach([EntryStatus.active, EntryStatus.inProgress, EntryStatus.completed, EntryStatus.resolved], id: \.self) { s in
                                Text(s.rawValue).tag(s)
                            }
                        }
                        .pickerStyle(.segmented)
                        
                        Button {
                            saveChanges()
                        } label: {
                            Text("Enregistrer")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(theme.accentGradient)
                                .cornerRadius(12)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Modifier")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Annuler") {
                        dismiss()
                    }
                    .foregroundColor(theme.primaryColor)
                }
            }
        }
    }
    
    private func saveChanges() {
        guard let mileageInt = Int(mileage) else { return }
        
        var updatedEntry = entry
        updatedEntry.title = title
        updatedEntry.notes = notes
        updatedEntry.status = status
        updatedEntry.date = date
        updatedEntry.mileage = mileageInt
        
        viewModel.updateEntry(updatedEntry)
        dismiss()
    }
}

