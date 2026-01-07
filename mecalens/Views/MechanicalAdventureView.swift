//
//  MechanicalAdventureView.swift
//  mecaLens1
//
//  Vue des cours et vidéos pédagogiques sur la mécanique
//

import SwiftUI

struct MechanicalAdventureView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedCourse: Course?
    
    let courses = CourseData.courses
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 12) {
                            Image(systemName: "book.fill")
                                .font(.system(size: 50, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.purple, Color.pink],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            
                            Text("Aventure Mécanique")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                            
                            Text("Apprenez à votre rythme")
                                .font(.system(size: 16))
                                .foregroundColor(theme.textSecondary)
                        }
                        .padding(.top, 20)
                        
                        // Liste des cours
                        LazyVStack(spacing: 16) {
                            ForEach(courses) { course in
                                CourseCard(course: course) {
                                    selectedCourse = course
                                }
                                .environmentObject(theme)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Cours & Vidéos")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(theme.textSecondary)
                    }
                }
            }
            .fullScreenCover(item: $selectedCourse) { course in
                CourseDetailView(course: course)
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
        }
    }
}

// MARK: - Course Card
struct CourseCard: View {
    @EnvironmentObject var theme: ThemeManager
    
    let course: Course
    let action: () -> Void
    
    private var colorForLevel: Color {
        switch course.level {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(colorForLevel.opacity(0.2))
                            .frame(width: 60, height: 60)
                        
                        Image(systemName: course.icon)
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundColor(colorForLevel)
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text(course.title)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        
                        Text(course.description)
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                            .lineLimit(2)
                    }
                    
                    Spacer()
                }
                
                HStack(spacing: 12) {
                    Label("\(course.duration) min", systemImage: "clock.fill")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(theme.textSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(theme.surfaceColor)
                        .cornerRadius(8)
                    
                    Label(course.level.rawValue, systemImage: "chart.bar.fill")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(colorForLevel)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(colorForLevel.opacity(0.15))
                        .cornerRadius(8)
                    
                    Spacer()
                    
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(colorForLevel)
                }
            }
            .padding(18)
            .background(theme.cardColor)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(colorForLevel.opacity(0.3), lineWidth: 1)
            )
            .shadow(color: theme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

