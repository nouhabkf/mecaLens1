//
//  AddEntryView.swift
//  mecaLens1
//
//  Vue pour ajouter manuellement une entrée au journal
//

import SwiftUI

struct AddEntryView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    let vehicle: Vehicle
    @ObservedObject var viewModel: MaintenanceViewModel
    
    @State private var entryType: EntryType = .maintenance
    @State private var title = ""
    @State private var notes = ""
    @State private var mileage = ""
    @State private var date = Date()
    @State private var status: EntryStatus = .active
    @State private var cost = ""
    @State private var mechanicName = ""
    @State private var reminderDate: Date?
    @State private var reminderMileage = ""
    @State private var hasReminder = false
    @State private var selectedPhotos: [UIImage] = []
    @State private var showImagePicker = false
    @State private var showAIReformulate = false
    @State private var reformulatedNotes: String?
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Type Selection
                        typeSelectionSection
                        
                        // Title
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Titre")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(theme.textPrimary)
                            
                            TextField("Ex: Vidange effectuée", text: $title)
                                .foregroundColor(theme.textPrimary)
                                .padding(16)
                                .background(theme.cardColor)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(theme.borderColor, lineWidth: 1)
                                )
                        }
                        
                        // Date & Mileage
                        HStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Date")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                
                                DatePicker("", selection: $date, displayedComponents: .date)
                                    .datePickerStyle(.compact)
                                    .labelsHidden()
                                    .padding(8)
                                    .background(theme.cardColor)
                                    .cornerRadius(12)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Kilométrage")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                
                                TextField("km", text: $mileage)
                                    .keyboardType(.numberPad)
                                    .foregroundColor(theme.textPrimary)
                                    .padding(16)
                                    .background(theme.cardColor)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(theme.borderColor, lineWidth: 1)
                                    )
                            }
                        }
                        
                        // Notes (champ principal)
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Notes")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                
                                Spacer()
                                
                                if !notes.isEmpty {
                                    Button {
                                        Task {
                                            if let reformulated = await viewModel.reformulateNotes(notes) {
                                                reformulatedNotes = reformulated
                                                showAIReformulate = true
                                            }
                                        }
                                    } label: {
                                        HStack(spacing: 4) {
                                            Image(systemName: "sparkles")
                                                .font(.system(size: 12))
                                            Text("Reformuler")
                                                .font(.system(size: 12, weight: .medium))
                                        }
                                        .foregroundColor(theme.primaryColor)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(theme.primaryColor.opacity(0.15))
                                        .cornerRadius(8)
                                    }
                                }
                            }
                            
                            TextEditor(text: $notes)
                                .foregroundColor(theme.textPrimary)
                                .frame(minHeight: 150)
                                .padding(12)
                                .background(theme.cardColor)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(theme.borderColor, lineWidth: 1)
                                )
                            
                            Text("Écrivez librement vos observations, diagnostics ou notes")
                                .font(.system(size: 12))
                                .foregroundColor(theme.textSecondary)
                        }
                        
                        // Photos
                        photosSection
                        
                        // Cost & Mechanic
                        HStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Coût (TND)")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                
                                TextField("0.00", text: $cost)
                                    .keyboardType(.decimalPad)
                                    .foregroundColor(theme.textPrimary)
                                    .padding(16)
                                    .background(theme.cardColor)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(theme.borderColor, lineWidth: 1)
                                    )
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Garage (optionnel)")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                
                                TextField("Nom du garage", text: $mechanicName)
                                    .foregroundColor(theme.textPrimary)
                                    .padding(16)
                                    .background(theme.cardColor)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(theme.borderColor, lineWidth: 1)
                                    )
                            }
                        }
                        
                        // Status
                        statusSection
                        
                        // Reminder
                        reminderSection
                        
                        // Save Button
                        Button {
                            saveEntry()
                        } label: {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Enregistrer")
                            }
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(theme.accentGradient)
                            .cornerRadius(15)
                            .shadow(color: theme.shadowColor, radius: 10, x: 0, y: 5)
                        }
                        .disabled(title.isEmpty || mileage.isEmpty)
                        .opacity(title.isEmpty || mileage.isEmpty ? 0.6 : 1.0)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Nouvelle entrée")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Annuler") {
                        dismiss()
                    }
                    .foregroundColor(theme.primaryColor)
                }
            }
            .sheet(isPresented: $showImagePicker) {
                AddContentImagePicker(selectedImage: Binding(
                    get: { selectedPhotos.first },
                    set: { if let img = $0 { selectedPhotos.append(img) } }
                ))
            }
            .alert("Notes reformulées", isPresented: $showAIReformulate) {
                Button("Utiliser") {
                    if let reformulated = reformulatedNotes {
                        notes = reformulated
                        reformulatedNotes = nil
                    }
                }
                Button("Annuler", role: .cancel) {
                    reformulatedNotes = nil
                }
            } message: {
                if let reformulated = reformulatedNotes {
                    Text(reformulated)
                }
            }
        }
    }
    
    // MARK: - Type Selection
    private var typeSelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Type d'entrée")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(EntryType.allCases, id: \.self) { type in
                        Button {
                            entryType = type
                        } label: {
                            VStack(spacing: 8) {
                                ZStack {
                                    Circle()
                                        .fill(entryType == type ? type.color : type.color.opacity(0.2))
                                        .frame(width: 50, height: 50)
                                    
                                    Image(systemName: type.icon)
                                        .font(.system(size: 22))
                                        .foregroundColor(entryType == type ? .white : type.color)
                                }
                                
                                Text(type.rawValue)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(theme.textPrimary)
                            }
                            .frame(width: 90)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Photos Section
    private var photosSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Photos (optionnel)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(selectedPhotos.enumerated()), id: \.offset) { index, photo in
                        ZStack(alignment: .topTrailing) {
                            Image(uiImage: photo)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            
                            Button {
                                selectedPhotos.remove(at: index)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.white)
                                    .background(Color.black.opacity(0.5))
                                    .clipShape(Circle())
                            }
                            .padding(4)
                        }
                    }
                    
                    Button {
                        showImagePicker = true
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(theme.surfaceColor)
                                .frame(width: 100, height: 100)
                            
                            VStack(spacing: 6) {
                                Image(systemName: "camera.fill")
                                    .font(.system(size: 24))
                                Text("Ajouter")
                                    .font(.system(size: 12))
                            }
                            .foregroundColor(theme.textSecondary)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Status Section
    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Statut")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            Picker("Statut", selection: $status) {
                ForEach([EntryStatus.active, EntryStatus.inProgress, EntryStatus.completed, EntryStatus.resolved], id: \.self) { status in
                    HStack {
                        Image(systemName: status.icon)
                        Text(status.rawValue)
                    }
                    .tag(status)
                }
            }
            .pickerStyle(.segmented)
        }
    }
    
    // MARK: - Reminder Section
    private var reminderSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: $hasReminder) {
                HStack {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 16))
                    Text("Rappel")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(theme.textPrimary)
            }
            .tint(theme.primaryColor)
            
            if hasReminder {
                VStack(spacing: 12) {
                    DatePicker("Rappel (date)", selection: Binding(
                        get: { reminderDate ?? Date() },
                        set: { reminderDate = $0 }
                    ), displayedComponents: .date)
                    
                    TextField("Rappel (kilométrage)", text: $reminderMileage)
                        .keyboardType(.numberPad)
                        .foregroundColor(theme.textPrimary)
                        .padding(12)
                        .background(theme.cardColor)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(theme.borderColor, lineWidth: 1)
                        )
                }
                .padding(12)
                .background(theme.surfaceColor)
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Save
    private func saveEntry() {
        guard let mileageInt = Int(mileage) else { return }
        
        let photoData = selectedPhotos.compactMap { $0.jpegData(compressionQuality: 0.8) }
        let costDouble = Double(cost.replacingOccurrences(of: ",", with: "."))
        let reminderMileageInt = reminderMileage.isEmpty ? nil : Int(reminderMileage)
        
        let entry = MaintenanceEntry(
            vehicleId: vehicle.id,
            date: date,
            mileage: mileageInt,
            entryType: entryType,
            title: title,
            notes: notes,
            photos: photoData,
            cost: costDouble,
            mechanicName: mechanicName.isEmpty ? nil : mechanicName,
            status: status,
            reminderDate: hasReminder ? reminderDate : nil,
            reminderMileage: reminderMileageInt
        )
        
        viewModel.addEntry(entry)
        dismiss()
    }
}

