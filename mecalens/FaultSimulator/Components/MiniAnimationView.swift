// File: MiniAnimationView.swift
//
//  MiniAnimationView.swift
//  mecaLens1
//
//  Animations explicatives pour les causes de pannes

import SwiftUI

struct MiniAnimationView: View {
    let type: PossibleCause.AnimationType
    @State private var rotation: Double = 0
    @State private var opacity: Double = 1.0
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            switch type {
            case .rotation:
                rotationAnimation
            case .leak:
                leakAnimation
            case .smoke:
                smokeAnimation
            case .vibration:
                vibrationAnimation
            case .none:
                EmptyView()
            }
        }
        .onAppear {
            startAnimation()
        }
    }
    
    // MARK: - Rotation Animation (Turbo)
    private var rotationAnimation: some View {
        ZStack {
            Circle()
                .stroke(Color.blue, lineWidth: 3)
                .frame(width: 60, height: 60)
            
            Circle()
                .fill(Color.blue.opacity(0.3))
                .frame(width: 50, height: 50)
            
            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.system(size: 24))
                .foregroundColor(.blue)
                .rotationEffect(.degrees(rotation))
        }
    }
    
    // MARK: - Leak Animation
    private var leakAnimation: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 0.6, green: 0.4, blue: 0.8).opacity(0.2))
                .frame(width: 80, height: 40)
            
            // Drops
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(Color(red: 0.6, green: 0.4, blue: 0.8))
                    .frame(width: 8, height: 8)
                    .offset(y: opacity * 20 + Double(index * 10))
                    .opacity(opacity)
            }
        }
    }
    
    // MARK: - Smoke Animation
    private var smokeAnimation: some View {
        ZStack {
            // Smoke particles
            ForEach(0..<5, id: \.self) { index in
                Circle()
                    .fill(Color.gray.opacity(0.6))
                    .frame(width: CGFloat(8 + index * 2), height: CGFloat(8 + index * 2))
                    .offset(
                        x: sin(Double(index) * 0.5 + opacity * 2) * 15,
                        y: -opacity * 30 - Double(index * 5)
                    )
                    .opacity(opacity)
            }
        }
    }
    
    // MARK: - Vibration Animation
    private var vibrationAnimation: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.red.opacity(0.3))
                .frame(width: 60, height: 60)
            
            Image(systemName: "waveform.path")
                .font(.system(size: 24))
                .foregroundColor(.red)
                .offset(x: sin(opacity * 10) * 5)
        }
    }
    
    // MARK: - Animation Logic
    private func startAnimation() {
        withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
            switch type {
            case .rotation:
                rotation = 360
            case .leak, .smoke:
                opacity = 0
            case .vibration:
                opacity = 1.0
            case .none:
                break
            }
        }
    }
}

