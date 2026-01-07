//
//  MechanicalLaboratoryView.swift
//  mecaLens1
//
//  Vue du laboratoire avec simulations et outils pratiques
//

import SwiftUI

struct MechanicalLaboratoryView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedTool: LabTool?
    
    let tools = [
        LabTool(
            id: "compression",
            title: "Calculateur de Compression",
            description: "Évaluez l'état d'un moteur via la compression des cylindres",
            icon: "gauge.high",
            color: Color.red
        ),
        LabTool(
            id: "performance",
            title: "Analyseur de Performance",
            description: "Analysez les performances théoriques d'un véhicule",
            icon: "chart.line.uptrend.xyaxis",
            color: Color.blue
        ),
        LabTool(
            id: "consumption",
            title: "Calculateur de Consommation",
            description: "Analysez et optimisez la consommation de carburant",
            icon: "fuelpump.fill",
            color: Color.green
        )
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 12) {
                            Image(systemName: "flask.fill")
                                .font(.system(size: 50, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.orange, Color.red],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            
                            Text("Laboratoire")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                            
                            Text("Expérimentez et testez vos connaissances")
                                .font(.system(size: 16))
                                .foregroundColor(theme.textSecondary)
                        }
                        .padding(.top, 20)
                        
                        // Liste des outils
                        LazyVStack(spacing: 16) {
                            ForEach(tools) { tool in
                                LabToolCard(tool: tool) {
                                    selectedTool = tool
                                }
                                .environmentObject(theme)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Laboratoire")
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
            .fullScreenCover(item: $selectedTool) { tool in
                Group {
                    switch tool.id {
                    case "compression":
                        CompressionCalculatorView()
                    case "performance":
                        PerformanceAnalyzerView()
                    case "consumption":
                        FuelConsumptionCalculatorView()
                    default:
                        EmptyView()
                    }
                }
                .environmentObject(theme)
                .environmentObject(languageManager)
            }
        }
    }
}

// MARK: - Lab Tool Model
struct LabTool: Identifiable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let color: Color
}

// MARK: - Lab Tool Card
struct LabToolCard: View {
    @EnvironmentObject var theme: ThemeManager
    
    let tool: LabTool
    let action: () -> Void
    
    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(tool.color.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: tool.icon)
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(tool.color)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(tool.title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Text(tool.description)
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(tool.color)
            }
            .padding(18)
            .background(theme.cardColor)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(tool.color.opacity(0.3), lineWidth: 1)
            )
            .shadow(color: theme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

