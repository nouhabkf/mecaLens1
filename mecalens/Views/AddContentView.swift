//
//  AddContentView.swift
//  mecaLens1
//
//  Vue pour ajouter du contenu à la bibliothèque
//

import SwiftUI

struct AddContentView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var partName = ""
    @State private var partCategory = ""
    @State private var partDescription = ""
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var showSuccessAlert = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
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
                        }
                        
                        Text(languageManager.localized("add_content"))
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        
                        Text(languageManager.localized("add_content_description"))
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    .padding(.top, 20)
                    
                    // Formulaire
                    VStack(spacing: 20) {
                        // Nom de la pièce
                        VStack(alignment: .leading, spacing: 8) {
                            Text(languageManager.localized("part_name"))
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(theme.textPrimary)
                            
                            TextField(languageManager.localized("enter_part_name"), text: $partName)
                                .textFieldStyle(CustomTextFieldStyle())
                                .environmentObject(theme)
                        }
                        
                        // Catégorie
                        VStack(alignment: .leading, spacing: 8) {
                            Text(languageManager.localized("category"))
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(theme.textPrimary)
                            
                            TextField(languageManager.localized("enter_category"), text: $partCategory)
                                .textFieldStyle(CustomTextFieldStyle())
                                .environmentObject(theme)
                        }
                        
                        // Description
                        VStack(alignment: .leading, spacing: 8) {
                            Text(languageManager.localized("description"))
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(theme.textPrimary)
                            
                            TextEditor(text: $partDescription)
                                .frame(minHeight: 100)
                                .padding(12)
                                .background(theme.surfaceColor)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(theme.borderColor, lineWidth: 1)
                                )
                        }
                        
                        // Image
                        VStack(alignment: .leading, spacing: 8) {
                            Text(languageManager.localized("image"))
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(theme.textPrimary)
                            
                            Button {
                                showImagePicker = true
                            } label: {
                                if let image = selectedImage {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 200)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                } else {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(theme.surfaceColor)
                                            .frame(height: 200)
                                        
                                        VStack(spacing: 12) {
                                            Image(systemName: "photo.badge.plus")
                                                .font(.system(size: 40))
                                                .foregroundColor(theme.primaryColor)
                                            
                                            Text(languageManager.localized("add_image"))
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundColor(theme.textSecondary)
                                        }
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Bouton de soumission
                    Button {
                        // Ici, vous pouvez ajouter la logique pour sauvegarder
                        showSuccessAlert = true
                    } label: {
                        HStack {
                            Text(languageManager.localized("submit"))
                                .font(.system(size: 16, weight: .semibold))
                            
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 18))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(theme.accentGradient)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                    .disabled(partName.isEmpty || partCategory.isEmpty)
                    .opacity(partName.isEmpty || partCategory.isEmpty ? 0.6 : 1.0)
                }
            }
            .background(theme.backgroundColor)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(theme.textSecondary)
                    }
                }
            }
            .sheet(isPresented: $showImagePicker) {
                AddContentImagePicker(selectedImage: $selectedImage)
            }
            .alert(languageManager.localized("success"), isPresented: $showSuccessAlert) {
                Button(languageManager.localized("ok")) {
                    dismiss()
                }
            } message: {
                Text(languageManager.localized("content_added_success"))
            }
        }
    }
}

// MARK: - Custom Text Field Style
struct CustomTextFieldStyle: TextFieldStyle {
    @EnvironmentObject var theme: ThemeManager
    
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(12)
            .background(theme.surfaceColor)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(theme.borderColor, lineWidth: 1)
            )
    }
}

// MARK: - Image Picker
struct AddContentImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: AddContentImagePicker
        
        init(_ parent: AddContentImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

