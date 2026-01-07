//
//  PDFExporter.swift
//  mecaLens1
//
//  Export du journal d'entretien en PDF
//

import Foundation
import PDFKit
import SwiftUI

class PDFExporter {
    
    static func generateMaintenanceReport(
        vehicle: Vehicle,
        entries: [MaintenanceEntry]
    ) -> URL? {
        let pdfMetaData = [
            kCGPDFContextCreator: "MecaLens",
            kCGPDFContextAuthor: "MecaLens App",
            kCGPDFContextTitle: "Carnet d'entretien - \(vehicle.displayName)"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageWidth = 8.5 * 72.0
        let pageHeight = 11 * 72.0
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { context in
            context.beginPage()
            
            var yPosition: CGFloat = 72
            
            // Header
            let headerText = "Carnet d'entretien"
            let headerFont = UIFont.boldSystemFont(ofSize: 24)
            let headerAttributes: [NSAttributedString.Key: Any] = [
                .font: headerFont,
                .foregroundColor: UIColor.black
            ]
            let headerSize = headerText.size(withAttributes: headerAttributes)
            headerText.draw(at: CGPoint(x: 72, y: yPosition), withAttributes: headerAttributes)
            yPosition += headerSize.height + 20
            
            // Vehicle Info
            var vehicleInfo = """
            Véhicule: \(vehicle.displayName)
            Kilométrage initial: \(vehicle.initialMileage) km
            Kilométrage actuel: \(vehicle.currentMileage) km
            """
            
            if let engine = vehicle.engineType {
                vehicleInfo += "\nMotorisation: \(engine)"
            }
            
            if let plate = vehicle.licensePlate {
                vehicleInfo += "\nImmatriculation: \(plate)"
            }
            
            let infoFont = UIFont.systemFont(ofSize: 12)
            let infoAttributes: [NSAttributedString.Key: Any] = [
                .font: infoFont,
                .foregroundColor: UIColor.darkGray
            ]
            let infoSize = vehicleInfo.size(withAttributes: infoAttributes)
            vehicleInfo.draw(at: CGPoint(x: 72, y: yPosition), withAttributes: infoAttributes)
            yPosition += infoSize.height + 30
            
            // Entries Section
            if !entries.isEmpty {
                let entriesTitle = "Journal d'entretien"
                let entriesTitleFont = UIFont.boldSystemFont(ofSize: 16)
                let entriesTitleAttributes: [NSAttributedString.Key: Any] = [
                    .font: entriesTitleFont,
                    .foregroundColor: UIColor.black
                ]
                entriesTitle.draw(at: CGPoint(x: 72, y: yPosition), withAttributes: entriesTitleAttributes)
                yPosition += 25
                
                let dateFormatter = DateFormatter()
                dateFormatter.dateStyle = .medium
                dateFormatter.locale = Locale(identifier: "fr_FR")
                
                for entry in entries.sorted(by: { $0.date > $1.date }) {
                    if yPosition > pageHeight - 150 {
                        context.beginPage()
                        yPosition = 72
                    }
                    
                    let dateString = dateFormatter.string(from: entry.date)
                    
                    // Entry header
                    let entryHeader = "\(dateString) - \(entry.mileage) km - \(entry.entryType.rawValue)"
                    let entryHeaderFont = UIFont.boldSystemFont(ofSize: 12)
                    let entryHeaderAttributes: [NSAttributedString.Key: Any] = [
                        .font: entryHeaderFont,
                        .foregroundColor: UIColor.black
                    ]
                    entryHeader.draw(at: CGPoint(x: 90, y: yPosition), withAttributes: entryHeaderAttributes)
                    yPosition += 18
                    
                    // Title
                    let titleText = "• \(entry.title)"
                    let titleFont = UIFont.systemFont(ofSize: 11, weight: .semibold)
                    let titleAttributes: [NSAttributedString.Key: Any] = [
                        .font: titleFont,
                        .foregroundColor: UIColor.darkGray
                    ]
                    titleText.draw(at: CGPoint(x: 100, y: yPosition), withAttributes: titleAttributes)
                    yPosition += 16
                    
                    // Notes
                    if !entry.notes.isEmpty {
                        let notesText = entry.notes
                        let notesFont = UIFont.systemFont(ofSize: 10)
                        let notesAttributes: [NSAttributedString.Key: Any] = [
                            .font: notesFont,
                            .foregroundColor: UIColor.gray
                        ]
                        let notesRect = CGRect(x: 100, y: yPosition, width: pageWidth - 120, height: 50)
                        notesText.draw(in: notesRect, withAttributes: notesAttributes)
                        yPosition += 40
                    }
                    
                    // Cost & Mechanic
                    if entry.cost != nil || entry.mechanicName != nil {
                        var detailText = ""
                        if let cost = entry.cost {
                            detailText += "Coût: \(String(format: "%.2f", cost)) TND"
                        }
                        if let mechanic = entry.mechanicName {
                            if !detailText.isEmpty { detailText += " | " }
                            detailText += "Garage: \(mechanic)"
                        }
                        
                        let detailFont = UIFont.systemFont(ofSize: 10, weight: .medium)
                        let detailAttributes: [NSAttributedString.Key: Any] = [
                            .font: detailFont,
                            .foregroundColor: UIColor.darkGray
                        ]
                        detailText.draw(at: CGPoint(x: 100, y: yPosition), withAttributes: detailAttributes)
                        yPosition += 16
                    }
                    
                    yPosition += 10
                }
            } else {
                let emptyText = "Aucune entrée dans le journal"
                let emptyFont = UIFont.systemFont(ofSize: 12)
                let emptyAttributes: [NSAttributedString.Key: Any] = [
                    .font: emptyFont,
                    .foregroundColor: UIColor.gray
                ]
                emptyText.draw(at: CGPoint(x: 72, y: yPosition), withAttributes: emptyAttributes)
            }
        }
        
        // Save to temporary file
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("maintenance_report_\(vehicle.id.uuidString).pdf")
        
        do {
            try data.write(to: tempURL)
            return tempURL
        } catch {
            print("Error writing PDF: \(error)")
            return nil
        }
    }
}
