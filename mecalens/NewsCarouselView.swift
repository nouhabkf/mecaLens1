//
//  NewsCarouselView.swift
//  mecaLens1
//
//  Created by mac01L04 on 24/11/2025.
//

import SwiftUI

struct NewsCarouselView: View {
    @StateObject private var newsService = NewsService()
    @EnvironmentObject var notifStore: NotificationsStore
    @Environment(\.openURL) private var openURL
    @State private var isRefreshing = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Actualités véhicules")
                        .font(.title3.bold())
                    Text("Flux Google News (import auto)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    Task { @MainActor in
                        isRefreshing = true
                        // Forcer le refresh en vidant d'abord
                        newsService.articles = []
                        await newsService.fetchVehicleNews(pageSize: 8)
                        isRefreshing = false
                    }
                } label: {
                    if isRefreshing {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 18, weight: .semibold))
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isRefreshing)
            }
            .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    if newsService.articles.isEmpty {
                        ProgressView()
                            .frame(width: 260, height: 160)
                    } else {
                        ForEach(newsService.articles) { art in
                            Button {
                                openURLAndAddNotif(art)
                            } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    // Image de l'article
                                    Group {
                                        if let img = art.urlToImage, !img.isEmpty, let url = URL(string: img) {
                                            AsyncImage(url: url) { phase in
                                                switch phase {
                                                case .success(let image):
                                                    image
                                                        .resizable()
                                                        .scaledToFill()
                                                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                                                case .failure(_):
                                                    placeholderImage
                                                case .empty:
                                                    ZStack {
                                                        placeholderImage
                                                        ProgressView()
                                                            .tint(.gray)
                                                    }
                                                @unknown default:
                                                    placeholderImage
                                                }
                                            }
                                            .frame(width: 260, height: 140)
                                            .clipped()
                                            .animation(.easeInOut(duration: 0.3), value: art.urlToImage)
                                        } else {
                                            placeholderImage
                                        }
                                    }
                                    .frame(width: 260, height: 140)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                    )
                                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                                    
                                    Text(art.title)
                                        .font(.subheadline.weight(.semibold))
                                        .lineLimit(2)
                                        .foregroundColor(.primary)
                                    
                                    if let desc = art.description, !desc.isEmpty {
                                        Text(desc)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                            .lineLimit(2)
                                    }
                                    
                                    if let published = art.publishedAt {
                                        Text(published.formatted(date: .abbreviated, time: .shortened))
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .frame(width: 260, alignment: .leading)
                                .padding(12)
                                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .shadow(color: .black.opacity(0.1), radius: 6, x: 0, y: 4)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            .task {
                await newsService.fetchVehicleNews()
            }
        }
    }
    
    private var placeholderImage: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        colors: [Color.gray.opacity(0.2), Color.gray.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(spacing: 8) {
                Image(systemName: "photo")
                    .font(.system(size: 30))
                    .foregroundColor(.gray.opacity(0.5))
                Text("Image")
                    .font(.caption2)
                    .foregroundColor(.gray.opacity(0.5))
            }
        }
    }
    
    private func openURLAndAddNotif(_ art: NewsArticle) {
        guard let url = URL(string: art.url) else { return }
        openURL(url)
        notifStore.add(title: art.title, body: art.description ?? "", url: art.url)
    }
}

