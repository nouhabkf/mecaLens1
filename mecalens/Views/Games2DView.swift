//
//  Games2DView.swift
//  mecaLens1
//
//  Vue des jeux 2D mécaniques éducatifs
//

import SwiftUI

struct Games2DView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedGameId: String?
    @State private var showEngineAssembly = false
    @State private var showQuiz = false
    @State private var showFaultDiagnosis = false
    @State private var showCircuit = false
    
    let games = [
        Game2D(
            id: "1",
            title: "Assemblage de Moteur",
            description: "Assemblez un moteur pièce par pièce et apprenez le rôle de chaque composant",
            icon: "engine.fill",
            color: Color.blue
        ),
        Game2D(
            id: "2",
            title: "Quiz Mécanique",
            description: "Testez vos connaissances avec des questions interactives sur la mécanique",
            icon: "questionmark.circle.fill",
            color: Color.green
        ),
        Game2D(
            id: "3",
            title: "Détection de Pannes",
            description: "Identifiez les pannes courantes en analysant des symptômes visuels",
            icon: "exclamationmark.triangle.fill",
            color: Color.orange
        ),
        Game2D(
            id: "4",
            title: "Circuit Électrique",
            description: "Comprenez les circuits électriques en créant vos propres montages",
            icon: "bolt.fill",
            color: Color.yellow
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
                            Image(systemName: "gamecontroller.fill")
                                .font(.system(size: 50, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.blue, Color.cyan],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            
                            Text("Jeux 2D Mécaniques")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                            
                            Text("Apprenez en vous amusant !")
                                .font(.system(size: 16))
                                .foregroundColor(theme.textSecondary)
                        }
                        .padding(.top, 20)
                        
                        // Liste des jeux
                        LazyVStack(spacing: 16) {
                            ForEach(games) { game in
                                Game2DCard(game: game, onPlay: {
                                    openGame(game.id)
                                })
                                .environmentObject(theme)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Jeux 2D")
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
            .fullScreenCover(isPresented: $showEngineAssembly) {
                EngineAssemblyGameView()
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
            .fullScreenCover(isPresented: $showQuiz) {
                MechanicalQuizView()
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
            .fullScreenCover(isPresented: $showFaultDiagnosis) {
                FaultDiagnosisGameView()
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
            .fullScreenCover(isPresented: $showCircuit) {
                ElectricalCircuitGameView()
                    .environmentObject(theme)
                    .environmentObject(languageManager)
            }
        }
    }
    
    private func openGame(_ gameId: String) {
        switch gameId {
        case "1":
            showEngineAssembly = true
        case "2":
            showQuiz = true
        case "3":
            showFaultDiagnosis = true
        case "4":
            showCircuit = true
        default:
            break
        }
    }
}

// MARK: - Game Model
struct Game2D: Identifiable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let color: Color
}

// MARK: - Game Card
struct Game2DCard: View {
    @EnvironmentObject var theme: ThemeManager
    
    let game: Game2D
    let onPlay: () -> Void
    
    var body: some View {
        Button(action: onPlay) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(game.color.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: game.icon)
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(game.color)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(game.title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Text(game.description)
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(game.color)
            }
            .padding(18)
            .background(theme.cardColor)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(game.color.opacity(0.3), lineWidth: 1)
            )
            .shadow(color: theme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

