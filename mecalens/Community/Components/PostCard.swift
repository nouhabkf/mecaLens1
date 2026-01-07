//
//  PostCard.swift
//  mecaLens1
//
//  Composant moderne de post style Facebook/Twitter
//

import SwiftUI

struct PostCard: View {
    @EnvironmentObject var theme: ThemeManager
    @ObservedObject var discussionService: DiscussionService
    @StateObject private var userManager = UserManager.shared
    
    @Binding var discussion: Discussion
    let onTap: () -> Void
    let onComment: () -> Void
    let onShare: () -> Void
    
    @State private var isLiked: Bool = false
    @State private var showImageFullScreen: ImageWrapper?
    
    var currentUserId: String? {
        userManager.currentUser?.id
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header - Auteur et date
            postHeader
            
            // Contenu
            postContent
            
            // Images
            if !discussion.photos.isEmpty {
                postImages
                    .fullScreenCover(item: $showImageFullScreen) { wrapper in
                        ImageFullScreenView(image: wrapper.image)
                            .environmentObject(theme)
                    }
            }
            
            // Stats et actions
            postActions
        }
        .background(theme.cardColor)
        .cornerRadius(16)
        .shadow(color: theme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 2)
        .onAppear {
            if let userId = currentUserId {
                isLiked = discussionService.isLiked(discussionId: discussion.id, userId: userId)
            }
        }
        .onChange(of: discussion.likedBy) { _ in
            if let userId = currentUserId {
                isLiked = discussionService.isLiked(discussionId: discussion.id, userId: userId)
            }
        }
    }
    
    // MARK: - Post Header
    private var postHeader: some View {
        HStack(spacing: 12) {
            // Avatar
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [theme.primaryColor, theme.accentColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 50, height: 50)
                
                Text(String(discussion.authorName.prefix(1)).uppercased())
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(discussion.authorName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.textPrimary)
                    
                    if discussion.isResolved {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.green)
                    }
                }
                
                HStack(spacing: 8) {
                    Text(formatDate(discussion.createdAt))
                        .font(.system(size: 13))
                        .foregroundColor(theme.textSecondary)
                    
                    if let partName = discussion.partId {
                        Text("•")
                            .foregroundColor(theme.textSecondary)
                        Text(partName)
                            .font(.system(size: 13))
                            .foregroundColor(theme.primaryColor)
                    }
                }
            }
            
            Spacer()
            
            // Menu options
            Menu {
                if let userId = currentUserId, userId == discussion.authorId {
                    Button(role: .destructive) {
                        // Delete post
                    } label: {
                        Label("Supprimer", systemImage: "trash")
                    }
                } else {
                    Button {
                        // Report
                    } label: {
                        Label("Signaler", systemImage: "flag")
                    }
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16))
                    .foregroundColor(theme.textSecondary)
                    .padding(8)
            }
        }
        .padding(16)
    }
    
    // MARK: - Post Content
    private var postContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Title
            Text(discussion.title)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(theme.textPrimary)
                .lineLimit(2)
            
            // Content
            Text(discussion.content)
                .font(.system(size: 15))
                .foregroundColor(theme.textSecondary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            
            // Category badge
            HStack(spacing: 8) {
                if let symptom = discussion.symptomType {
                    Label(symptom.rawValue, systemImage: symptom.icon)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(theme.primaryColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(theme.primaryColor.opacity(0.1))
                        .cornerRadius(12)
                }
                
                Label(discussion.category.rawValue, systemImage: discussion.category.icon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(theme.accentColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(theme.accentColor.opacity(0.1))
                    .cornerRadius(12)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }
    
    // MARK: - Post Images
    @ViewBuilder
    private var postImages: some View {
        let images = discussion.photoImages
        
        if images.count == 1 {
            // Single image - full width
            Image(uiImage: images[0])
                .resizable()
                .scaledToFill()
                .frame(height: 300)
                .clipped()
                .onTapGesture {
                    showImageFullScreen = ImageWrapper(image: images[0])
                }
        } else if images.count == 2 {
            // Two images side by side
            HStack(spacing: 2) {
                ForEach(0..<2, id: \.self) { index in
                    Image(uiImage: images[index])
                        .resizable()
                        .scaledToFill()
                        .frame(width: UIScreen.main.bounds.width / 2 - 20, height: 200)
                        .clipped()
                        .onTapGesture {
                            showImageFullScreen = ImageWrapper(image: images[index])
                        }
                }
            }
        } else {
            // Grid layout
            VStack(spacing: 2) {
                HStack(spacing: 2) {
                    ForEach(0..<min(2, images.count), id: \.self) { index in
                        Image(uiImage: images[index])
                            .resizable()
                            .scaledToFill()
                            .frame(width: (UIScreen.main.bounds.width - 40) / 2, height: 150)
                            .clipped()
                            .onTapGesture {
                                showImageFullScreen = ImageWrapper(image: images[index])
                            }
                    }
                }
                
                if images.count > 2 {
                    HStack(spacing: 2) {
                        ForEach(2..<min(4, images.count), id: \.self) { index in
                            ZStack {
                                Image(uiImage: images[index])
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: (UIScreen.main.bounds.width - 40) / 2, height: 150)
                                    .clipped()
                                
                                if images.count > 4 && index == 3 {
                                    Color.black.opacity(0.5)
                                    
                                    Text("+\(images.count - 4)")
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                            .onTapGesture {
                                showImageFullScreen = ImageWrapper(image: images[index])
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Post Actions
    private var postActions: some View {
        VStack(spacing: 0) {
            Divider()
                .background(theme.borderColor)
            
            // Stats row
            HStack {
                if discussion.likeCount > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.red)
                        Text("\(discussion.likeCount)")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(theme.textSecondary)
                    }
                }
                
                if discussion.answerCount > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "bubble.left.fill")
                            .font(.system(size: 12))
                            .foregroundColor(theme.textSecondary)
                        Text("\(discussion.answerCount) commentaires")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(theme.textSecondary)
                    }
                }
                
                Spacer()
                
                if discussion.shareCount > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "arrowshape.turn.up.right.fill")
                            .font(.system(size: 12))
                            .foregroundColor(theme.textSecondary)
                        Text("\(discussion.shareCount)")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(theme.textSecondary)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            
            Divider()
                .background(theme.borderColor)
            
            // Action buttons
            HStack(spacing: 0) {
                // Like button
                Button {
                    if let userId = currentUserId {
                        discussionService.toggleLike(discussionId: discussion.id, userId: userId)
                        if let index = discussionService.discussions.firstIndex(where: { $0.id == discussion.id }) {
                            discussion = discussionService.discussions[index]
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: isLiked ? "heart.fill" : "heart")
                            .font(.system(size: 18))
                            .foregroundColor(isLiked ? .red : theme.textSecondary)
                        Text("J'aime")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(isLiked ? .red : theme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                }
                
                Divider()
                    .frame(height: 20)
                    .background(theme.borderColor)
                
                // Comment button
                Button {
                    onComment()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "bubble.left")
                            .font(.system(size: 18))
                            .foregroundColor(theme.textSecondary)
                        Text("Commenter")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(theme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                }
                
                Divider()
                    .frame(height: 20)
                    .background(theme.borderColor)
                
                // Share button
                Button {
                    discussionService.shareDiscussion(discussionId: discussion.id)
                    if let index = discussionService.discussions.firstIndex(where: { $0.id == discussion.id }) {
                        discussion = discussionService.discussions[index]
                    }
                    onShare()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrowshape.turn.up.right")
                            .font(.system(size: 18))
                            .foregroundColor(theme.textSecondary)
                        Text("Partager")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(theme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                }
            }
            .padding(.horizontal, 8)
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Image Full Screen View
struct ImageFullScreenView: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    let image: UIImage
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .ignoresSafeArea()
            
            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white.opacity(0.8))
                            .padding()
                    }
                }
                Spacer()
            }
        }
    }
}

// Wrapper pour UIImage dans fullScreenCover
struct ImageWrapper: Identifiable {
    let id = UUID()
    let image: UIImage
}

