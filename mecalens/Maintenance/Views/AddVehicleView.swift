//
//  AddVehicleView.swift
//  mecaLens1
//
//  Vue pour ajouter un nouveau véhicule avec formulaire complet et validation
//

import SwiftUI
import UIKit

struct AddVehicleView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @ObservedObject var viewModel: MaintenanceViewModel
    
    // Form Fields
    @State private var brand = ""
    @State private var model = ""
    @State private var year = Calendar.current.component(.year, from: Date())
    @State private var mileage = ""
    @State private var licensePlate = ""
    @State private var description = ""
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var showImageSourcePicker = false
    
    // Validation
    @State private var brandError = false
    @State private var modelError = false
    @State private var mileageError = false
    @State private var showSuccessAlert = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var isSaving = false
    
    // Navigation to reminders
    @State private var savedVehicleId: UUID?
    @State private var showAddReminders = false
    
    var canSave: Bool {
        !brand.trimmingCharacters(in: .whitespaces).isEmpty &&
        !model.trimmingCharacters(in: .whitespaces).isEmpty &&
        !mileage.trimmingCharacters(in: .whitespaces).isEmpty &&
        Int(mileage.trimmingCharacters(in: .whitespaces)) != nil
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
                        
                        // Photo Section
                        photoSection
                            .padding(.horizontal, 20)
                        
                        // Form Fields
                        VStack(spacing: 20) {
                            // Marque
                            nameField(
                                title: "Marque *",
                                text: $brand,
                                placeholder: "Ex: BMW, Mercedes, Peugeot",
                                error: brandError,
                                errorMessage: "La marque est obligatoire"
                            )
                            
                            // Modèle
                            nameField(
                                title: "Modèle *",
                                text: $model,
                                placeholder: "Ex: 340d, Classe A, 308",
                                error: modelError,
                                errorMessage: "Le modèle est obligatoire"
                            )
                            
                            // Année et Kilométrage
                            HStack(spacing: 16) {
                                yearField
                                
                                mileageField
                            }
                            
                            // Numéro de plaque
                            nameField(
                                title: "Numéro de plaque",
                                text: $licensePlate,
                                placeholder: "Ex: AB-123-CD",
                                error: false,
                                errorMessage: ""
                            )
                            
                            // Description
                            descriptionField
                        }
                        .padding(.horizontal, 20)
                        
                        // Save Button
                        saveButton
                            .padding(.horizontal, 20)
                            .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Nouveau véhicule")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                                .imageScale(.medium)
                            Text("Retour")
                                .font(.system(size: 17))
                        }
                        .foregroundColor(theme.primaryColor)
                    }
                }
            }
            .confirmationDialog("Sélectionner une source", isPresented: $showImageSourcePicker, titleVisibility: .visible) {
                Button("Galerie photo") {
                    showImagePicker = true
                }
                
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button("Caméra") {
                        showImagePicker = true
                    }
                }
                
                Button("Annuler", role: .cancel) {}
            }
            .sheet(isPresented: $showImagePicker) {
                AddContentImagePicker(selectedImage: $selectedImage)
            }
            .alert("Succès", isPresented: $showSuccessAlert) {
                Button("Ajouter des rappels") {
                    showAddReminders = true
                }
                Button("Plus tard") {
                    dismiss()
                }
            } message: {
                Text("Le véhicule a été ajouté avec succès !")
            }
            .alert("Erreur", isPresented: $showErrorAlert) {
                Button("OK") {}
            } message: {
                Text(errorMessage)
            }
            .fullScreenCover(isPresented: $showAddReminders) {
                if let vehicleId = savedVehicleId {
                    AddRemindersView(vehicleId: vehicleId, viewModel: viewModel)
                        .environmentObject(theme)
                        .environmentObject(languageManager)
                }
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
                
                Image(systemName: "car.fill")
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
            
            Text("Ajouter un véhicule")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(theme.textPrimary)
            
            Text("Remplissez tous les champs obligatoires (*)")
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Photo Section
    private var photoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Photo du véhicule")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            Button {
                showImageSourcePicker = true
            } label: {
                if let image = selectedImage {
                    ZStack(alignment: .topTrailing) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        Button {
                            selectedImage = nil
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.white)
                                .background(Color.black.opacity(0.6))
                                .clipShape(Circle())
                        }
                        .padding(8)
                    }
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(theme.surfaceColor)
                            .frame(height: 200)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(theme.borderColor, lineWidth: 1)
                            )
                        
                        VStack(spacing: 12) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 40))
                                .foregroundColor(theme.primaryColor)
                                .imageScale(.large)
                            
                            Text("Ajouter une photo")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(theme.textPrimary)
                            
                            Text("Appuyez pour sélectionner")
                                .font(.system(size: 12))
                                .foregroundColor(theme.textSecondary)
                        }
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Name Field
    private func nameField(title: String, text: Binding<String>, placeholder: String, error: Bool, errorMessage: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
            }
            
            TextField(placeholder, text: text)
                .padding(14)
                .background(theme.cardColor)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(error ? Color.red : theme.borderColor, lineWidth: error ? 2 : 1)
                )
                .foregroundColor(theme.textPrimary)
                .autocapitalization(.words)
                .onChange(of: text.wrappedValue) { oldValue, newValue in
                    if title.contains("Marque") {
                        brandError = false
                    } else if title.contains("Modèle") {
                        modelError = false
                    }
                }
            
            if error && !errorMessage.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                        .imageScale(.small)
                    
                    Text(errorMessage)
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                }
            }
        }
    }
    
    // MARK: - Year Field
    private var yearField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Année")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            Picker("Année", selection: $year) {
                ForEach(1950...Calendar.current.component(.year, from: Date()), id: \.self) { yearValue in
                    Text("\(yearValue)").tag(yearValue)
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
    }
    
    // MARK: - Mileage Field
    private var mileageField: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Kilométrage *")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
            }
            
            TextField("0", text: $mileage)
                .keyboardType(.numberPad)
                .frame(height: 50)
                .padding(.horizontal, 12)
                .background(theme.cardColor)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(mileageError ? Color.red : theme.borderColor, lineWidth: mileageError ? 2 : 1)
                )
                .foregroundColor(theme.textPrimary)
                .onChange(of: mileage) { oldValue, newValue in
                    mileageError = false
                }
            
            if mileageError {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                        .imageScale(.small)
                    
                    Text("Le kilométrage est obligatoire et doit être un nombre")
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                }
            }
        }
    }
    
    // MARK: - Description Field
    private var descriptionField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Description (optionnel)")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            ZStack(alignment: .topLeading) {
                if description.isEmpty {
                    Text("Ajoutez des notes sur votre véhicule...")
                        .foregroundColor(theme.textSecondary.opacity(0.6))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 8)
                }
                
                TextEditor(text: $description)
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
        }
    }
    
    // MARK: - Save Button
    private var saveButton: some View {
        Button {
            validateAndSave()
        } label: {
            HStack {
                if isSaving {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Enregistrer le véhicule")
                        .font(.system(size: 16, weight: .semibold))
                    
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 18))
                        .imageScale(.medium)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background {
                if canSave && !isSaving {
                    theme.accentGradient
                } else {
                    Color.gray.opacity(0.5)
                }
            }
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(!canSave || isSaving)
    }
    
    // MARK: - Validation & Save
    private func validateAndSave() {
        // Réinitialiser les erreurs
        brandError = false
        modelError = false
        mileageError = false
        
        // Validation
        var hasError = false
        
        if brand.trimmingCharacters(in: .whitespaces).isEmpty {
            brandError = true
            hasError = true
        }
        
        if model.trimmingCharacters(in: .whitespaces).isEmpty {
            modelError = true
            hasError = true
        }
        
        guard let mileageInt = Int(mileage.trimmingCharacters(in: .whitespaces)), mileageInt >= 0 else {
            mileageError = true
            hasError = true
            return
        }
        
        if hasError {
            errorMessage = "Veuillez remplir tous les champs obligatoires"
            showErrorAlert = true
            return
        }
        
        // Sauvegarder
        saveVehicle(mileage: mileageInt)
    }
    
    private func saveVehicle(mileage: Int) {
        isSaving = true
        
        let photoData = selectedImage?.jpegData(compressionQuality: 0.8)
        
        let vehicle = Vehicle(
            brand: brand.trimmingCharacters(in: .whitespaces),
            model: model.trimmingCharacters(in: .whitespaces),
            year: year,
            initialMileage: mileage,
            currentMileage: mileage,
            licensePlate: licensePlate.trimmingCharacters(in: .whitespaces).isEmpty ? nil : licensePlate.trimmingCharacters(in: .whitespaces),
            photoData: photoData
        )
        
        viewModel.addVehicle(vehicle)
        savedVehicleId = vehicle.id
        
        isSaving = false
        showSuccessAlert = true
    }
}
