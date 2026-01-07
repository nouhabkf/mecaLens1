//
//  AddPartView.swift
//  mecaLens1
//
//  Vue pour ajouter une nouvelle pièce à la bibliothèque avec workflow complet
//  1. Sélection de catégorie (existante ou nouvelle)
//  2. Formulaire avec nom, photo, description
//

import SwiftUI
import UIKit

struct AddPartView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @ObservedObject var libraryService: LibraryService
    
    @State private var selectedCategory: String?
    @State private var showCategorySelection = true
    @State private var showAddPartForm = false
    
    @State private var partName = ""
    @State private var partDescription = ""
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var showImageSourcePicker = false
    @State private var showSuccessAlert = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var isSaving = false
    
    // Validation
    @State private var nameError = false
    @State private var descriptionError = false
    @State private var imageError = false
    
    var canSave: Bool {
        !partName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !partDescription.trimmingCharacters(in: .whitespaces).isEmpty &&
        selectedImage != nil &&
        selectedCategory != nil
    }
    
    var body: some View {
        Group {
            if showCategorySelection {
                CategorySelectionView(
                    libraryService: libraryService,
                    selectedCategory: Binding(
                        get: { selectedCategory },
                        set: { selectedCategory = $0 }
                    ),
                    showAddPartForm: $showAddPartForm
                )
                .onChange(of: showAddPartForm) { oldValue, newValue in
                    if newValue {
                        showCategorySelection = false
                    }
                }
            } else {
                addPartFormView
            }
        }
    }
    
    // MARK: - Add Part Form View
    private var addPartFormView: some View {
        NavigationStack {
            ZStack {
                theme.surfaceColor
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        headerSection
                            .padding(.top, 20)
                        
                        // Catégorie sélectionnée (affichage)
                        if let category = selectedCategory {
                            selectedCategorySection(category: category)
                                .padding(.horizontal, 20)
                        }
                        
                        // Formulaire
                        VStack(spacing: 20) {
                            // Nom de la pièce
                            nameSection
                            
                            // Photo
                            photoSection
                            
                            // Description
                            descriptionSection
                        }
                        .padding(.horizontal, 20)
                        
                        // Bouton de sauvegarde
                        saveButton
                            .padding(.horizontal, 20)
                            .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Nouvelle pièce")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        if showAddPartForm {
                            showAddPartForm = false
                            showCategorySelection = true
                        } else {
                            dismiss()
                        }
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
                        // TODO: Implémenter la caméra si nécessaire
                        showImagePicker = true
                    }
                }
                
                Button("Annuler", role: .cancel) {}
            }
            .sheet(isPresented: $showImagePicker) {
                AddContentImagePicker(selectedImage: $selectedImage)
            }
            .alert("Succès", isPresented: $showSuccessAlert) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("La pièce a été ajoutée avec succès à la bibliothèque !")
            }
            .alert("Erreur", isPresented: $showErrorAlert) {
                Button("OK") {}
            } message: {
                Text(errorMessage)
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
                
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [theme.primaryColor, theme.accentColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .imageScale(.large)
            }
            
            Text("Ajouter une pièce")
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
    
    // MARK: - Selected Category Section
    private func selectedCategorySection(category: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.green)
                .imageScale(.medium)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Catégorie sélectionnée")
                    .font(.system(size: 12))
                    .foregroundColor(theme.textSecondary)
                
                Text(category)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
            }
            
            Spacer()
            
            Button {
                showAddPartForm = false
                showCategorySelection = true
                selectedCategory = nil
            } label: {
                Text("Changer")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.primaryColor)
            }
        }
        .padding(14)
        .background(theme.cardColor)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(theme.borderColor.opacity(0.5), lineWidth: 1.5)
        )
    }
    
    // MARK: - Name Section
    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Nom de la pièce")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                
                Text("*")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.red)
            }
            
            TextField("Ex: Alternateur", text: $partName)
                .padding(14)
                .background(theme.cardColor)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(nameError ? Color.red : theme.borderColor, lineWidth: nameError ? 2 : 1)
                )
                .foregroundColor(theme.textPrimary)
                .autocapitalization(.words)
                .onChange(of: partName) { oldValue, newValue in
                    nameError = false
                }
            
            if nameError {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                        .imageScale(.small)
                    
                    Text("Le nom de la pièce est obligatoire")
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                }
            }
        }
    }
    
    // MARK: - Photo Section
    private var photoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Photo de la pièce")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                
                Text("*")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.red)
            }
            
            Button {
                showImageSourcePicker = true
            } label: {
                if let image = selectedImage {
                    ZStack(alignment: .topTrailing) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 250)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        Button {
                            selectedImage = nil
                            imageError = false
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
                            .frame(height: 250)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(imageError ? Color.red : theme.borderColor, lineWidth: imageError ? 2 : 1)
                            )
                        
                        VStack(spacing: 12) {
                            Image(systemName: "photo.badge.plus")
                                .font(.system(size: 50))
                                .foregroundColor(imageError ? .red : theme.primaryColor)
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
            
            if imageError {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                        .imageScale(.small)
                    
                    Text("Une photo est obligatoire")
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                }
            }
        }
    }
    
    // MARK: - Description Section
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Description")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                
                Text("*")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.red)
            }
            
            ZStack(alignment: .topLeading) {
                if partDescription.isEmpty {
                    Text("Décrivez la pièce, son rôle, ses caractéristiques...")
                        .foregroundColor(theme.textSecondary.opacity(0.6))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 8)
                }
                
                TextEditor(text: $partDescription)
                    .frame(minHeight: 150)
                    .padding(8)
                    .background(theme.cardColor)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(descriptionError ? Color.red : theme.borderColor, lineWidth: descriptionError ? 2 : 1)
                    )
                    .foregroundColor(theme.textPrimary)
                    .onChange(of: partDescription) { oldValue, newValue in
                        descriptionError = false
                    }
            }
            
            HStack {
                if descriptionError {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.red)
                            .imageScale(.small)
                        
                        Text("La description est obligatoire")
                            .font(.system(size: 12))
                            .foregroundColor(.red)
                    }
                }
                
                Spacer()
                
                Text("\(partDescription.count) caractères")
                    .font(.system(size: 12))
                    .foregroundColor(theme.textSecondary)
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
                    Text("Enregistrer la pièce")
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
        nameError = false
        descriptionError = false
        imageError = false
        
        // Validation
        var hasError = false
        
        if partName.trimmingCharacters(in: .whitespaces).isEmpty {
            nameError = true
            hasError = true
        }
        
        if partDescription.trimmingCharacters(in: .whitespaces).isEmpty {
            descriptionError = true
            hasError = true
        }
        
        if selectedImage == nil {
            imageError = true
            hasError = true
        }
        
        if hasError {
            errorMessage = "Veuillez remplir tous les champs obligatoires"
            showErrorAlert = true
            return
        }
        
        // Sauvegarder
        savePart()
    }
    
    private func savePart() {
        guard let image = selectedImage,
              let category = selectedCategory else { return }
        
        isSaving = true
        
        // Créer un ID unique pour la nouvelle pièce
        let newPartId = UUID().uuidString
        
        // Sauvegarder l'image dans le dossier Documents
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let imagesFolder = documentsPath.appendingPathComponent("user_parts")
        
        // Créer le dossier s'il n'existe pas
        do {
            try FileManager.default.createDirectory(at: imagesFolder, withIntermediateDirectories: true)
        } catch {
            errorMessage = "Erreur lors de la création du dossier: \(error.localizedDescription)"
            showErrorAlert = true
            isSaving = false
            return
        }
        
        // Sauvegarder l'image
        let imageFileName = "\(newPartId).jpg"
        let imagePath = imagesFolder.appendingPathComponent(imageFileName)
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            errorMessage = "Erreur lors de la compression de l'image"
            showErrorAlert = true
            isSaving = false
            return
        }
        
        do {
            try imageData.write(to: imagePath)
            
            // Créer la nouvelle pièce
            let newPart = LibraryPart(
                id: newPartId,
                name: partName.trimmingCharacters(in: .whitespaces),
                category: category,
                images: ["user_parts/\(imageFileName)"],
                shortDescription: partDescription.trimmingCharacters(in: .whitespaces),
                longDescription: partDescription.trimmingCharacters(in: .whitespaces),
                tags: []
            )
            
            // Ajouter à la bibliothèque via le service
            libraryService.addPart(newPart)
            
            // Recharger la bibliothèque pour mettre à jour les catégories
            Task {
                await libraryService.loadLibrary()
                await MainActor.run {
                    isSaving = false
                    showSuccessAlert = true
                }
            }
        } catch {
            errorMessage = "Erreur lors de la sauvegarde: \(error.localizedDescription)"
            showErrorAlert = true
            isSaving = false
        }
    }
}
