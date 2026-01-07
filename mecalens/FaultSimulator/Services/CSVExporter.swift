// File: CSVExporter.swift
//
//  CSVExporter.swift
//  mecaLens1
//
//  Export des diagnostics en CSV

import Foundation

class CSVExporter {
    
    static func generateDiagnosisCSV(_ diagnosis: FaultDiagnosis) -> URL? {
        var csvContent = "Date, Symptôme, Cause Probable, Probabilité, Urgence, Statut Résolution\n"
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short
        
        let dateString = dateFormatter.string(from: diagnosis.createdAt)
        
        for cause in diagnosis.possibleCauses {
            let line = String(format: "\"%@\", \"%@\", \"%@\", %.0f%%, \"%@\", \"%@\"\n",
                dateString,
                diagnosis.context.symptom.rawValue,
                cause.title,
                cause.probability * 100,
                cause.urgency.rawValue,
                diagnosis.resolutionStatus?.rawValue ?? "Non résolu"
            )
            csvContent += line
        }
        
        // Ajouter les notes si disponibles
        if let feedback = diagnosis.feedback, !feedback.isEmpty {
            csvContent += "\nNotes:\n"
            csvContent += "\"\(feedback)\"\n"
        }
        
        // Sauvegarder dans un fichier temporaire
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("diagnosis_\(diagnosis.id.uuidString).csv")
        
        do {
            try csvContent.write(to: tempURL, atomically: true, encoding: .utf8)
            return tempURL
        } catch {
            print("Error writing CSV: \(error)")
            return nil
        }
    }
    
    static func generateDiagnosisPDF(_ diagnosis: FaultDiagnosis) -> URL? {
        // Utiliser PDFExporter similaire au module Maintenance
        // Pour l'instant, retourner nil (peut être implémenté plus tard)
        return nil
    }
}

