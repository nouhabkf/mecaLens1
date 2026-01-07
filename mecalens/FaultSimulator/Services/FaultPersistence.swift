// File: FaultPersistence.swift
//
//  FaultPersistence.swift
//  mecaLens1
//
//  Persistance des diagnostics

import Foundation

@MainActor
class FaultPersistence: ObservableObject {
    static let shared = FaultPersistence()
    
    private let diagnosesFileName = "fault_diagnoses.json"
    
    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private init() {}
    
    func saveDiagnoses(_ diagnoses: [FaultDiagnosis]) {
        let url = documentsURL.appendingPathComponent(diagnosesFileName)
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(diagnoses)
            try data.write(to: url)
        } catch {
            print("Error saving diagnoses: \(error)")
        }
    }
    
    func loadDiagnoses() -> [FaultDiagnosis] {
        let url = documentsURL.appendingPathComponent(diagnosesFileName)
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([FaultDiagnosis].self, from: data)
        } catch {
            print("Error loading diagnoses: \(error)")
            return []
        }
    }
}

