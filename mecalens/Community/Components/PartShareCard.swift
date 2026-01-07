//
//  PartShareCard.swift
//  mecaLens1
//
//  Carte stylisée pour partager une pièce
//

import SwiftUI

struct PartShareCard: View {
    @EnvironmentObject var theme: ThemeManager
    let part: LibraryPart
    
    @State private var shareImage: UIImage?
    @State private var showShareSheet = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Header avec logo
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("mecaLens")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("Partage de pièce")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                
                Image(systemName: "wrench.and.screwdriver.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.white)
            }
            .padding(20)
            .background(theme.primaryColor)
            
            // Content
            VStack(spacing: 16) {
                // Part Image
                if let imageURL = part.images.first,
                   let url = URL(string: imageURL) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFit()
                    } placeholder: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(theme.surfaceColor)
                                .frame(height: 200)
                            
                            Image(systemName: "photo.fill")
                                .font(.system(size: 40))
                                .foregroundColor(theme.textSecondary)
                        }
                    }
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(theme.surfaceColor)
                            .frame(height: 200)
                        
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 50))
                            .foregroundColor(theme.primaryColor)
                    }
                }
                
                // Part Info
                VStack(alignment: .leading, spacing: 8) {
                    Text(part.name)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Label(part.category, systemImage: "tag.fill")
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                    
                    if !part.shortDescription.isEmpty {
                        Text(part.shortDescription)
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                            .lineLimit(3)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // QR Code Placeholder
                VStack(spacing: 8) {
                    Image(systemName: "qrcode")
                        .font(.system(size: 40))
                        .foregroundColor(theme.primaryColor)
                    
                    Text("Scanner pour ouvrir dans mecaLens")
                        .font(.system(size: 12))
                        .foregroundColor(theme.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(theme.surfaceColor)
                .cornerRadius(12)
            }
            .padding(20)
            .background(Color.white)
        }
        .cornerRadius(20)
        .shadow(color: theme.shadowColor, radius: 20, x: 0, y: 10)
        .frame(width: 350)
    }
}

// MARK: - Share Sheet Helper
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

