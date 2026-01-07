//
//  CreatePostView.swift
//  mecaLens1
//
//  Vue de création de post style Facebook
//

import SwiftUI

struct CreatePostView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @StateObject private var discussionService = DiscussionService.shared
    @StateObject private var userManager = UserManager.shared
    
    @State private var content = ""
    @State private var selectedCategory: DiscussionCategory = .question
    @State private var selectedSymptom: SymptomType?
    @State private var selectedPhotos: [UIImage] = []
    @State private var showImagePicker = false
    @State private var showCategoryPicker = false
    
    var canSubmit: Bool {
        !content.isEmpty && content.count >= 10
    }
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Content area
                ScrollView {
                    VStack(spacing: 20) {
                        // User info
                        userInfoSection
                        
                        // Text input
                        textInputSection
                        
                        // Photos preview
                        if !selectedPhotos.isEmpty {
                            photosPreviewSection
                        }
                        
                        // Options
                        optionsSection
                    }
                    .padding(16)
                }
            }
        }
        .navigationTitle("Créer une publication")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Annuler") {
                    dismiss()
                }
                .foregroundColor(theme.primaryColor)
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    submitPost()
                } label: {
                    Text("Publier")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(canSubmit ? theme.primaryColor : theme.textSecondary)
                }
                .disabled(!canSubmit)
            }
        }
        .sheet(isPresented: $showImagePicker) {
            AddContentImagePicker(selectedImage: Binding(
                get: { selectedPhotos.first },
                set: { if let img = $0 { selectedPhotos.append(img) } }
            ))
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
            }
            
            Spacer()
            
            Text("Nouvelle publication")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            
            Spacer()
            
            Button {
                submitPost()
            } label: {
                Text("Publier")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(canSubmit ? theme.primaryColor : theme.textSecondary)
            }
            .disabled(!canSubmit)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
    }
    
    // MARK: - User Info
    private var userInfoSection: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [theme.primaryColor, theme.accentColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 50, height: 50)
                
                if let userName = userManager.currentUser?.fullName ?? userManager.currentUser?.email {
                    Text(String(userName.prefix(1)).uppercased())
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(userManager.currentUser?.fullName ?? userManager.currentUser?.email ?? "Utilisateur")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                
                Menu {
                    ForEach(DiscussionCategory.allCases, id: \.self) { category in
                        Button {
                            selectedCategory = category
                        } label: {
                            HStack {
                                Text(category.rawValue)
                                if selectedCategory == category {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: selectedCategory.icon)
                            .font(.system(size: 12))
                        Text(selectedCategory.rawValue)
                            .font(.system(size: 13))
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10))
                    }
                    .foregroundColor(theme.textSecondary)
                }
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Text Input
    private var textInputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextEditor(text: $content)
                .font(.system(size: 17))
                .foregroundColor(theme.textPrimary)
                .frame(minHeight: 150)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .overlay(
                    Group {
                        if content.isEmpty {
                            VStack {
                                HStack {
                                    Text("De quoi voulez-vous parler ?")
                                        .font(.system(size: 17))
                                        .foregroundColor(theme.textSecondary)
                                    Spacer()
                                }
                                Spacer()
                            }
                            .padding(.horizontal, 5)
                            .padding(.vertical, 8)
                            .allowsHitTesting(false)
                        }
                    },
                    alignment: .topLeading
                )
            
            HStack {
                Text("\(content.count) caractères")
                    .font(.system(size: 12))
                    .foregroundColor(theme.textSecondary)
                
                Spacer()
                
                if !content.isEmpty && content.count < 10 {
                    Text("Minimum 10 caractères")
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                }
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Photos Preview
    private var photosPreviewSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(Array(selectedPhotos.enumerated()), id: \.offset) { index, photo in
                    ZStack(alignment: .topTrailing) {
                        Image(uiImage: photo)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 120, height: 120)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        Button {
                            selectedPhotos.remove(at: index)
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.white)
                                .background(Color.black.opacity(0.5))
                                .clipShape(Circle())
                        }
                        .padding(6)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
    }
    
    // MARK: - Options
    private var optionsSection: some View {
        VStack(spacing: 12) {
            // Add photo
            Button {
                showImagePicker = true
            } label: {
                HStack {
                    Image(systemName: "photo.on.rectangle")
                        .font(.system(size: 20))
                        .foregroundColor(theme.primaryColor)
                    Text("Ajouter une photo")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(theme.textPrimary)
                    Spacer()
                }
                .padding(16)
                .background(Color(.systemBackground))
                .cornerRadius(12)
            }
            
            // Symptom type (optional)
            if selectedCategory == .question {
                Menu {
                    Button {
                        selectedSymptom = nil
                    } label: {
                        HStack {
                            Text("Aucun")
                            if selectedSymptom == nil {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                    
                    ForEach(SymptomType.allCases, id: \.self) { symptom in
                        Button {
                            selectedSymptom = symptom
                        } label: {
                            HStack {
                                Text(symptom.rawValue)
                                if selectedSymptom == symptom {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack {
                        Image(systemName: selectedSymptom?.icon ?? "tag")
                            .font(.system(size: 20))
                            .foregroundColor(theme.primaryColor)
                        Text(selectedSymptom?.rawValue ?? "Type de symptôme (optionnel)")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(selectedSymptom != nil ? theme.textPrimary : theme.textSecondary)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .font(.system(size: 12))
                            .foregroundColor(theme.textSecondary)
                    }
                    .padding(16)
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                }
            }
        }
    }
    
    // MARK: - Submit
    private func submitPost() {
        guard let userId = userManager.currentUser?.id,
              let userName = userManager.currentUser?.fullName ?? userManager.currentUser?.email else {
            return
        }
        
        let photoData = selectedPhotos.compactMap { $0.jpegData(compressionQuality: 0.8) }
        
        // Utiliser le contenu comme titre et contenu
        let title = content.components(separatedBy: "\n").first ?? content
        let postContent = content
        
        let discussion = Discussion(
            partId: nil,
            vehicleId: nil,
            authorId: userId,
            authorName: userName,
            title: title,
            content: postContent,
            symptomType: selectedSymptom,
            conditions: nil,
            category: selectedCategory,
            photos: photoData
        )
        
        discussionService.createDiscussion(discussion)
        dismiss()
    }
}

