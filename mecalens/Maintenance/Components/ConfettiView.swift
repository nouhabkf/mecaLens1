// File: ConfettiView.swift
//
//  ConfettiView.swift
//  mecaLens1
//
//  Animation de confetti pour célébrer la complétion d'une tâche

import SwiftUI

struct ConfettiView: View {
    @State private var animate = false
    @State private var particles: [Particle] = []
    
    let colors: [Color] = [.red, .blue, .green, .yellow, Color(red: 0.6, green: 0.4, blue: 0.8), .purple, .pink]
    
    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                Circle()
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size)
                    .offset(
                        x: animate ? particle.endX : particle.startX,
                        y: animate ? particle.endY : particle.startY
                    )
                    .opacity(animate ? 0 : 1)
            }
        }
        .onAppear {
            generateParticles()
            withAnimation(.easeOut(duration: 2.0)) {
                animate = true
            }
        }
    }
    
    private func generateParticles() {
        particles = (0..<50).map { _ in
            Particle(
                color: colors.randomElement() ?? .blue,
                size: CGFloat.random(in: 4...8),
                startX: CGFloat.random(in: -50...50),
                startY: CGFloat.random(in: -50...50),
                endX: CGFloat.random(in: -200...200),
                endY: CGFloat.random(in: 200...400)
            )
        }
    }
}

struct Particle: Identifiable {
    let id = UUID()
    let color: Color
    let size: CGFloat
    let startX: CGFloat
    let startY: CGFloat
    let endX: CGFloat
    let endY: CGFloat
}

// MARK: - Checkmark Animation
struct CheckmarkAnimationView: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.green)
                .frame(width: 80, height: 80)
                .scaleEffect(scale)
                .opacity(opacity)
            
            Image(systemName: "checkmark")
                .font(.system(size: 40, weight: .bold))
                .foregroundColor(.white)
                .scaleEffect(scale)
                .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.easeOut(duration: 0.3)) {
                    scale = 0.8
                    opacity = 0
                }
            }
        }
    }
}

