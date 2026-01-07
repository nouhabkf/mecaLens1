// File: FaultContextView.swift
//
//  FaultContextView.swift
//  mecaLens1
//
//  Vue pour saisir le contexte de la panne

import SwiftUI

struct FaultContextView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    let symptom: Symptom
    @ObservedObject var viewModel: FaultSimulatorViewModel
    let onFinished: (FaultDiagnosis) -> Void
    
    @State private var speed = ""
    @State private var rpm = ""
    @State private var load = "normale"
    @State private var temperature = "normale"
    @State private var notes = ""
    @State private var isAnalyzing = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Symptom Display
                    symptomHeader
                    
                    // Context Fields
                    contextFields
                    
                    // Analyze Button
                    analyzeButton
                }
                .padding(20)
            }
            .background(theme.backgroundColor)
            .navigationTitle("Contexte")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.backward")
                            .foregroundColor(theme.primaryColor)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Annuler") {
                        dismiss()
                    }
                    .foregroundColor(theme.primaryColor)
                }
            }
        }
    }
    
    // MARK: - Symptom Header
    private var symptomHeader: some View {
        VStack(spacing: 12) {
            Image(systemName: symptom.icon)
                .font(.system(size: 50))
                .foregroundColor(theme.primaryColor)
            
            Text(symptom.rawValue)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(theme.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(theme.cardColor)
        .cornerRadius(20)
    }
    
    // MARK: - Context Fields (spécifiques par symptôme)
    private var contextFields: some View {
        VStack(spacing: 20) {
            switch symptom {
            case .noise:
                noiseContext
            case .vibration:
                vibrationContext
            case .smoke:
                smokeContext
            case .smell:
                smellContext
            case .overheating:
                overheatingContext
            case .powerLoss:
                powerLossContext
            case .hardStart:
                hardStartContext
            case .other:
                genericContext
            }
        }
    }

    // MARK: - Contextes spécialisés
    private var noiseContext: some View {
        VStack(spacing: 20) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Vitesse au moment du bruit (km/h)")
                        .font(.system(size: 14, weight: .semibold))
                    TextField("ex: 50", text: $speed)
                        .keyboardType(.numberPad)
                        .textFieldStyle(CustomTextFieldStyle())
                        .environmentObject(theme)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Régime moteur (tr/min)")
                        .font(.system(size: 14, weight: .semibold))
                    TextField("ex: 2500", text: $rpm)
                        .keyboardType(.numberPad)
                        .textFieldStyle(CustomTextFieldStyle())
                        .environmentObject(theme)
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Type de charge")
                    .font(.system(size: 14, weight: .semibold))
                Picker("Charge", selection: $load) {
                    Text("Décélération").tag("décélération")
                    Text("Régime stabilisé").tag("stabilisé")
                    Text("Accélération").tag("accélération")
                }
                .pickerStyle(.segmented)
            }
            
            notesSection(title: "Décrivez le bruit (cliquetis, sifflement, grincement...)")
        }
    }

    private var vibrationContext: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Vitesse où la vibration est la plus forte (km/h)")
                    .font(.system(size: 14, weight: .semibold))
                TextField("ex: 110", text: $speed)
                    .keyboardType(.numberPad)
                    .textFieldStyle(CustomTextFieldStyle())
                    .environmentObject(theme)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Se produit surtout")
                    .font(.system(size: 14, weight: .semibold))
                Picker("Charge", selection: $load) {
                    Text("Au freinage").tag("freinage")
                    Text("En ligne droite").tag("ligne droite")
                    Text("En virage").tag("virage")
                }
                .pickerStyle(.segmented)
            }
            
            notesSection(title: "Zone ressentie (volant, siège, pédales...)")
        }
    }

    private var smokeContext: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Couleur de la fumée")
                    .font(.system(size: 14, weight: .semibold))
                Picker("Température", selection: $temperature) {
                    Text("Bleue").tag("bleue")
                    Text("Blanche").tag("blanche")
                    Text("Noire").tag("noire")
                }
                .pickerStyle(.segmented)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Moment d'apparition")
                    .font(.system(size: 14, weight: .semibold))
                Picker("Charge", selection: $load) {
                    Text("Au démarrage").tag("démarrage")
                    Text("À l'accélération").tag("accélération")
                    Text("En continu").tag("continu")
                }
                .pickerStyle(.segmented)
            }
            
            notesSection(title: "Informations supplémentaires (odeur, consommation d'huile, etc.)")
        }
    }

    private var smellContext: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Type d'odeur")
                    .font(.system(size: 14, weight: .semibold))
                Picker("Température", selection: $temperature) {
                    Text("Brûlé").tag("brûlé")
                    Text("Carburant").tag("carburant")
                    Text("Plastique").tag("plastique")
                }
                .pickerStyle(.segmented)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Contexte")
                    .font(.system(size: 14, weight: .semibold))
                Picker("Charge", selection: $load) {
                    Text("Après freinage").tag("freinage")
                    Text("Après forte charge").tag("charge")
                    Text("En permanence").tag("permanent")
                }
                .pickerStyle(.segmented)
            }
            
            notesSection(title: "Localisation (habitacle, extérieur, roue, capot...)")
        }
    }

    private var overheatingContext: some View {
        VStack(spacing: 20) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Vitesse (km/h)")
                        .font(.system(size: 14, weight: .semibold))
                    TextField("ex: 90", text: $speed)
                        .keyboardType(.numberPad)
                        .textFieldStyle(CustomTextFieldStyle())
                        .environmentObject(theme)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Température extérieure (°C)")
                        .font(.system(size: 14, weight: .semibold))
                    TextField("ex: 30", text: $temperature)
                        .keyboardType(.numberPad)
                        .textFieldStyle(CustomTextFieldStyle())
                        .environmentObject(theme)
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Contexte")
                    .font(.system(size: 14, weight: .semibold))
                Picker("Charge", selection: $load) {
                    Text("Ville / bouchons").tag("ville")
                    Text("Autoroute").tag("autoroute")
                    Text("Montée / charge").tag("montée")
                }
                .pickerStyle(.segmented)
            }
            
            notesSection(title: "Observations (ventilateur, perte de liquide, voyant, etc.)")
        }
    }

    private var powerLossContext: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Situation de perte de puissance")
                    .font(.system(size: 14, weight: .semibold))
                Picker("Charge", selection: $load) {
                    Text("Montée").tag("montée")
                    Text("Dépassement").tag("dépassement")
                    Text("Chargé / remorque").tag("remorque")
                }
                .pickerStyle(.segmented)
            }
            
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Vitesse (km/h)")
                        .font(.system(size: 14, weight: .semibold))
                    TextField("ex: 80", text: $speed)
                        .keyboardType(.numberPad)
                        .textFieldStyle(CustomTextFieldStyle())
                        .environmentObject(theme)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Régime (tr/min)")
                        .font(.system(size: 14, weight: .semibold))
                    TextField("ex: 3000", text: $rpm)
                        .keyboardType(.numberPad)
                        .textFieldStyle(CustomTextFieldStyle())
                        .environmentObject(theme)
                }
            }
            
            notesSection(title: "Messages au tableau de bord, fumée, à-coups...")
        }
    }

    private var hardStartContext: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Température moteur")
                    .font(.system(size: 14, weight: .semibold))
                Picker("Température", selection: $temperature) {
                    Text("À froid").tag("froid")
                    Text("À chaud").tag("chaud")
                    Text("Toujours").tag("toujours")
                }
                .pickerStyle(.segmented)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Type de carburant")
                    .font(.system(size: 14, weight: .semibold))
                Picker("Charge", selection: $load) {
                    Text("Essence").tag("essence")
                    Text("Diesel").tag("diesel")
                    Text("Autre").tag("autre")
                }
                .pickerStyle(.segmented)
            }
            
            notesSection(title: "Symptômes associés (fumée, cliquetis, voyants...)")
        }
    }

    private var genericContext: some View {
        VStack(spacing: 20) {
            notesSection(title: "Décrivez le problème le plus précisément possible")
        }
    }

    // MARK: - Notes helper
    private func notesSection(title: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
            TextEditor(text: $notes)
                .frame(minHeight: 100)
                .padding(12)
                .background(theme.surfaceColor)
                .cornerRadius(12)
        }
    }
    
    // MARK: - Analyze Button
    private var analyzeButton: some View {
        Button {
            analyze()
        } label: {
            HStack {
                if isAnalyzing {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "magnifyingglass")
                }
                Text(isAnalyzing ? "Analyse en cours..." : "Analyser")
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(theme.accentGradient)
            .cornerRadius(12)
        }
        .disabled(isAnalyzing)
    }
    
    private func analyze() {
        isAnalyzing = true
        
        let context = FaultContext(
            symptom: symptom,
            speed: Int(speed),
            rpm: Int(rpm),
            load: load,
            temperature: temperature,
            additionalNotes: notes.isEmpty ? nil : notes
        )
        
        Task {
            await viewModel.analyzeFault(context: context)
            isAnalyzing = false
            if let latest = viewModel.diagnoses.first {
                onFinished(latest)
            }
            dismiss()
        }
    }
}

// MARK: - Initializer
extension FaultContextView {
    init(symptom: Symptom, viewModel: FaultSimulatorViewModel) {
        self.init(symptom: symptom, viewModel: viewModel, onFinished: { _ in })
    }
}

