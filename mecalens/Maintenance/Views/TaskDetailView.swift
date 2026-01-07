// File: TaskDetailView.swift
//
//  TaskDetailView.swift
//  mecaLens1
//
//  Vue de détail d'une tâche d'entretien avec checklist

import SwiftUI

struct TaskDetailView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @State var task: MaintenanceTask
    let vehicle: Vehicle
    @ObservedObject var viewModel: MaintenanceViewModel
    
    @State private var showMarkComplete = false
    @State private var showReminder = false
    @State private var reminderDate = Date()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Description
                    descriptionSection
                    
                    // Checklist
                    checklistSection
                    
                    // Info
                    infoSection
                    
                    // Actions
                    actionsSection
                }
                .padding(20)
            }
            .background(theme.backgroundColor)
            .navigationTitle(task.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                    .foregroundColor(theme.primaryColor)
                }
            }
            .sheet(isPresented: $showMarkComplete) {
                MarkCompleteView(task: task, vehicle: vehicle, viewModel: viewModel)
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
            .sheet(isPresented: $showReminder) {
                ReminderView(task: task, vehicle: vehicle, viewModel: viewModel, date: $reminderDate)
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
        }
    }
    
    // MARK: - Sections
    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: task.category.icon)
                .font(.system(size: 50))
                .foregroundColor(task.priority.color)
            
            Text(task.category.rawValue)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(theme.cardColor)
        .cornerRadius(20)
    }
    
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Description")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            Text(task.description)
                .font(.system(size: 15))
                .foregroundColor(theme.textSecondary)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    private var checklistSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Checklist")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            ForEach($task.checklist) { $item in
                ChecklistRow(item: $item)
                    .environmentObject(theme)
            }
        }
        .padding(16)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    private var infoSection: some View {
        VStack(spacing: 12) {
            if let frequencyKm = task.frequencyKm {
                InfoRow(icon: "gauge", title: "Fréquence", value: "\(frequencyKm) km")
            }
            if let frequencyMonths = task.frequencyMonths {
                InfoRow(icon: "calendar", title: "Fréquence", value: "\(frequencyMonths) mois")
            }
            InfoRow(icon: "clock", title: "Durée estimée", value: "\(task.estimatedDuration) min")
            InfoRow(icon: "exclamationmark.triangle", title: "Priorité", value: task.priority.rawValue)
        }
        .padding(16)
        .background(theme.cardColor)
        .cornerRadius(16)
    }
    
    private var actionsSection: some View {
        VStack(spacing: 12) {
            Button {
                showMarkComplete = true
            } label: {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Marquer comme fait")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(theme.accentGradient)
                .cornerRadius(12)
            }
            
            Button {
                showReminder = true
            } label: {
                HStack {
                    Image(systemName: "bell.fill")
                    Text("Programmer un rappel")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(theme.primaryColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(theme.primaryColor.opacity(0.1))
                .cornerRadius(12)
            }
        }
    }
}

// MARK: - Checklist Row
struct ChecklistRow: View {
    @EnvironmentObject var theme: ThemeManager
    @Binding var item: ChecklistItem
    
    var body: some View {
        Button {
            item.isCompleted.toggle()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(item.isCompleted ? .green : theme.textSecondary)
                
                Text(item.title)
                    .font(.system(size: 15))
                    .foregroundColor(item.isCompleted ? theme.textSecondary : theme.textPrimary)
                    .strikethrough(item.isCompleted)
                
                Spacer()
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Info Row
struct InfoRow: View {
    @EnvironmentObject var theme: ThemeManager
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(theme.primaryColor)
                .frame(width: 24)
            
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(theme.textPrimary)
        }
    }
}

// MARK: - Mark Complete View
struct MarkCompleteView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    let task: MaintenanceTask
    let vehicle: Vehicle
    @ObservedObject var viewModel: MaintenanceViewModel
    
    @State private var mileage = ""
    @State private var cost = ""
    @State private var notes = ""
    @State private var photos: [UIImage] = []
    @State private var showImagePicker = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    TextField("Kilométrage", text: $mileage)
                        .keyboardType(.numberPad)
                        .textFieldStyle(CustomTextFieldStyle())
                        .environmentObject(theme)
                    
                    TextField("Coût (optionnel)", text: $cost)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(CustomTextFieldStyle())
                        .environmentObject(theme)
                    
                    TextEditor(text: $notes)
                        .frame(minHeight: 100)
                        .padding(12)
                        .background(theme.surfaceColor)
                        .cornerRadius(12)
                    
                    // Photos
                    if !photos.isEmpty {
                        ScrollView(.horizontal) {
                            HStack {
                                ForEach(photos.indices, id: \.self) { index in
                                    Image(uiImage: photos[index])
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 100, height: 100)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    }
                    
                    Button {
                        showImagePicker = true
                    } label: {
                        Label("Ajouter une photo", systemImage: "camera.fill")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(theme.surfaceColor)
                            .cornerRadius(12)
                    }
                    
                    Button {
                        saveRecord()
                    } label: {
                        Text("Enregistrer")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(theme.accentGradient)
                            .cornerRadius(12)
                    }
                    .disabled(mileage.isEmpty)
                }
                .padding(20)
            }
            .navigationTitle("Marquer comme fait")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showImagePicker) {
                AddContentImagePicker(selectedImage: Binding(
                    get: { photos.last },
                    set: { if let img = $0 { photos.append(img) } }
                ))
            }
        }
    }
    
    private func saveRecord() {
        guard let mileageInt = Int(mileage) else { return }
        let costDouble = Double(cost)
        let photoData = photos.compactMap { $0.jpegData(compressionQuality: 0.8) }
        
        let record = MaintenanceRecord(
            vehicleId: vehicle.id,
            taskId: task.id,
            mileage: mileageInt,
            cost: costDouble,
            notes: notes.isEmpty ? nil : notes,
            photos: photoData
        )
        
        viewModel.addRecord(record)
        viewModel.updateTask(task, for: vehicle.id)
        dismiss()
    }
}

// MARK: - Reminder View
struct ReminderView: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    let task: MaintenanceTask
    let vehicle: Vehicle
    @ObservedObject var viewModel: MaintenanceViewModel
    @Binding var date: Date
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                DatePicker("Date du rappel", selection: $date, displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.wheel)
                    .padding()
                
                Button {
                    Task {
                        await viewModel.scheduleReminder(for: task, vehicle: vehicle, date: date)
                        dismiss()
                    }
                } label: {
                    Text("Programmer")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(theme.accentGradient)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle("Rappel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
            }
        }
    }
}

