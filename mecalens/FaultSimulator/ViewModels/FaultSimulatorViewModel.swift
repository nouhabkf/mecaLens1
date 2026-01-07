// File: FaultSimulatorViewModel.swift
//
//  FaultSimulatorViewModel.swift
//  mecaLens1
//
//  ViewModel pour le simulateur d'avarie (MVVM)

import Foundation
import SwiftUI

@MainActor
class FaultSimulatorViewModel: ObservableObject {
    @Published var diagnoses: [FaultDiagnosis] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let engine = FaultEngine()
    private let persistence = FaultPersistence.shared
    
    init() {
        loadData()
        if diagnoses.isEmpty {
            loadMockData()
        }
    }
    
    // MARK: - Data Loading
    func loadData() {
        diagnoses = persistence.loadDiagnoses()
    }
    
    func saveData() {
        persistence.saveDiagnoses(diagnoses)
    }
    
    // MARK: - Analyze Fault
    func analyzeFault(context: FaultContext) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let causes = await engine.analyzeFault(context: context)
            
            let diagnosis = FaultDiagnosis(
                context: context,
                possibleCauses: causes
            )
            
            diagnoses.insert(diagnosis, at: 0)
            saveData()
        } catch {
            errorMessage = "Erreur lors de l'analyse: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    // MARK: - Update Diagnosis
    func updateDiagnosis(_ diagnosis: FaultDiagnosis) {
        if let index = diagnoses.firstIndex(where: { $0.id == diagnosis.id }) {
            diagnoses[index] = diagnosis
            saveData()
        }
    }
    
    // MARK: - Delete Diagnosis
    func deleteDiagnosis(_ diagnosis: FaultDiagnosis) {
        diagnoses.removeAll { $0.id == diagnosis.id }
        saveData()
    }
    
    // MARK: - Mock Data
    private func loadMockData() {
        let mockContext = FaultContext(
            symptom: .noise,
            speed: 80,
            rpm: 3000,
            load: "normale",
            temperature: "chaude"
        )
        
        let mockCauses = [
            PossibleCause(
                title: "Sifflement du turbo",
                description: "Un sifflement aigu peut indiquer une fuite dans le système de suralimentation.",
                probability: 0.35,
                partIds: ["turbo"],
                animationType: .rotation,
                urgency: .high
            )
        ]
        
        let mockDiagnosis = FaultDiagnosis(
            context: mockContext,
            possibleCauses: mockCauses
        )
        
        diagnoses.append(mockDiagnosis)
        saveData()
    }
}

