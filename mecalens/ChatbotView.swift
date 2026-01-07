//
//  ChatbotVoiceAssistant.swift
//  mecaLens1
//

import SwiftUI
import AVFoundation
import Speech

struct ChatMessage: Identifiable {
    enum Role {
        case user, bot
    }
    
    let id = UUID()
    let role: Role
    let text: String
}

struct ChatbotView: View {
    @Binding var showChatbot: Bool
    @State private var messages: [ChatMessage] = [
        ChatMessage(role: .bot, text: "Bonjour ! Posez-moi une question ou appuyez sur le micro pour lancer l'assistant vocal.")
    ]
    @State private var inputText = ""
    @State private var isSending = false
    @State private var isRecording = false
    @FocusState private var isInputFocused: Bool
    @State private var showMicrophoneAlert = false
    @State private var microphoneAlertMessage = ""
    
    @StateObject private var transcriber = VoiceTranscriber()
    @StateObject private var speaker = VoiceSpeaker()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 12) {
                            ForEach(messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .onChange(of: messages.count) { _ in
                        if let last = messages.last?.id {
                            withAnimation {
                                proxy.scrollTo(last, anchor: .bottom)
                            }
                        }
                    }
                }
                
                if isSending {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("Assistant en cours d'écriture...")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                inputSection
            }
            .padding()
            .navigationTitle("Assistant vocal")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") {
                        showChatbot = false
                    }
                }
            }
        }
        .onReceive(transcriber.$transcript) { transcript in
            if isRecording {
                inputText = transcript
            }
        }
        .onChange(of: isRecording) { newValue in
            if !newValue && !transcriber.transcript.isEmpty {
                // Quand on arrête l'enregistrement, garder le texte transcrit
                inputText = transcriber.transcript
            }
        }
        .onDisappear {
            transcriber.stopTranscribing()
            speaker.stop()
        }
        .alert("Permission Microphone", isPresented: $showMicrophoneAlert) {
            Button("Réglages") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Annuler", role: .cancel) {}
        } message: {
            Text(microphoneAlertMessage)
        }
    }
    
    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                TextField("Dictez ou tapez votre question", text: $inputText, axis: .vertical)
                    .focused($isInputFocused)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3)
                
                Button {
                    toggleRecording()
                } label: {
                    Image(systemName: isRecording ? "waveform.circle.fill" : "mic.circle.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(isRecording ? .red : .primary)
                        .accessibilityLabel(isRecording ? "Arrêter la dictée" : "Démarrer la dictée vocale")
                }
                
                Button {
                    Task { await sendMessage() }
                } label: {
                    Image(systemName: "paperplane.circle.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(inputText.isEmpty ? .gray : .accentColor)
                        .accessibilityLabel("Envoyer")
                }
                .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSending)
            }
            
            Text("Le micro déclenche la reconnaissance vocale. L'assistant lit aussi les réponses.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    private func toggleRecording() {
        if isRecording {
            transcriber.stopTranscribing()
            isRecording = false
            // Si on avait du texte transcrit, l'envoyer automatiquement
            if !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Task {
                    await sendMessage()
                }
            }
        } else {
            // Vérifier et demander la permission micro si nécessaire
            Task {
                // Vérifier d'abord le statut actuel
                let currentStatus = AVAudioSession.sharedInstance().recordPermission
                
                // Si la permission n'a jamais été demandée, la demander maintenant
                if currentStatus == .undetermined {
                    AVAudioSession.sharedInstance().requestRecordPermission { granted in
                        if granted {
                            print("Micro activé ✅")
                        } else {
                            print("Micro refusé ❌")
                        }
                    }
                    // Attendre un peu pour que la permission soit traitée
                    try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconde
                }
                
                let micStatus = await checkMicrophonePermission()
                
                if micStatus == .denied {
                    // Permission refusée, afficher une alerte pour rediriger vers les réglages
                    print("Micro refusé ❌")
                    microphoneAlertMessage = "L'accès au micro est nécessaire pour la dictée vocale. Veuillez autoriser l'accès au micro dans les Réglages de votre iPhone."
                    showMicrophoneAlert = true
                    return
                }
                
                // Si la permission est autorisée, continuer
                if micStatus == .granted {
                    print("Micro activé ✅")
                }
                
                do {
                    // Arrêter la lecture si en cours
                    speaker.stop()
                    
                    try await transcriber.startTranscribing()
                    isRecording = true
                    inputText = "" // Réinitialiser le texte
                } catch {
                    let errorMessage: String
                    if let voiceError = error as? VoiceTranscriberError {
                        errorMessage = voiceError.localizedDescription ?? "Erreur inconnue"
                        // Si c'est une erreur de permission, afficher l'alerte
                        if case .microphoneDenied = voiceError {
                            microphoneAlertMessage = "L'accès au micro est nécessaire pour la dictée vocale. Veuillez autoriser l'accès au micro dans les Réglages de votre iPhone."
                            showMicrophoneAlert = true
                        }
                    } else {
                        errorMessage = "Impossible de démarrer la dictée : \(error.localizedDescription)"
                    }
                    
                    messages.append(ChatMessage(
                        role: .bot,
                        text: "❌ \(errorMessage)\n\nVous pouvez toujours taper votre question manuellement."
                    ))
                    isRecording = false
                }
            }
        }
    }
    
    private func checkMicrophonePermission() async -> AVAudioSession.RecordPermission {
        await withCheckedContinuation { continuation in
            let status = AVAudioSession.sharedInstance().recordPermission
            continuation.resume(returning: status)
        }
    }
    
    private func sendMessage() async {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        messages.append(ChatMessage(role: .user, text: trimmed))
        inputText = ""
        isSending = true
        isRecording = false
        transcriber.stopTranscribing()
        
        do {
            let response = try await ChatbotService.shared.sendMessage(trimmed)
            messages.append(ChatMessage(role: .bot, text: response))
            speaker.speak(response)
        } catch {
            messages.append(ChatMessage(role: .bot, text: "Erreur: \(error.localizedDescription)"))
        }
        
        isSending = false
    }
}

private struct MessageBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.role == .bot {
                bubble
                Spacer(minLength: 30)
            } else {
                Spacer(minLength: 30)
                bubble
            }
        }
    }
    
    private var bubble: some View {
        Text(message.text)
            .padding(12)
            .foregroundColor(message.role == .bot ? .primary : .white)
            .background(
                Group {
                    if message.role == .bot {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color(.systemGray6))
                    } else {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.accentColor)
                    }
                }
            )
    }
}

// MARK: - Chatbot service

@MainActor
class ChatbotService: ObservableObject {
    static let shared = ChatbotService()
    private init() {}
    
    private func getAPIKey() -> String? {
        Bundle.main.object(forInfoDictionaryKey: "DEEPSEEK_API_KEY") as? String
    }
    
    // Modèle DeepSeek pour des réponses précises et rapides
    private let model = "deepseek-chat" // Modèle principal DeepSeek
    private var apiURL: String {
        "https://api.deepseek.com/v1/chat/completions"
    }
    
    func sendMessage(_ message: String) async throws -> String {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            return generateFallbackResponse(for: message)
        }
        
        guard let url = URL(string: apiURL) else {
            throw ChatbotError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30.0 // Timeout de 30 secondes pour des réponses plus longues
        
        // Prompt système professionnel et structuré pour des réponses précises
        let systemInstruction = """
        Tu es un expert en mécanique automobile de niveau professionnel avec plus de 20 ans d'expérience. Tu es l'assistant intelligent de MecaLens, une application spécialisée en diagnostic automobile et identification de pièces.
        
        DIRECTIVES STRICTES:
        1. Réponds UNIQUEMENT en français, de manière claire et structurée
        2. Analyse la question de manière approfondie avant de répondre
        3. Fournis des réponses PRÉCISES, DÉTAILLÉES et TECHNIQUEMENT EXACTES
        4. Structure ta réponse avec des sections claires (Problème, Causes, Solutions, Conseils)
        5. Inclus des informations spécifiques : marques, modèles, années, références techniques
        6. Pour les diagnostics : liste TOUTES les causes possibles par ordre de probabilité
        7. Pour les pièces : donne les caractéristiques techniques, compatibilité, prix indicatifs
        8. Cite des exemples concrets et des cas réels quand c'est pertinent
        9. Si la question est vague, pose des questions de clarification
        10. Si tu ne connais pas quelque chose, dis-le clairement et oriente vers des ressources
        11. Utilise un langage technique mais accessible, avec explications des termes complexes
        12. Sois exhaustif mais organisé (300-500 mots pour des questions complexes)
        
        DOMAINES D'EXPERTISE COMPLETS:
        - Moteurs : Essence (atmo, turbo), Diesel (HDI, TDI), Électrique, Hybride, GPL
        - Transmission : Manuelle, Automatique, CVT, DSG, Boîte séquentielle
        - Système de freinage : Disques, Tambours, ABS, ESP, Frein à main
        - Électricité : Batterie, Alternateur, Démarreur, Faisceaux, Calculateurs, Capteurs
        - Refroidissement : Radiateur, Pompe à eau, Thermostat, Vase d'expansion, Ventilateur
        - Suspension : Amortisseurs, Ressorts, Triangles, Rotules, Biellettes
        - Direction : Crémaillère, Rotules, Cardans, Servo-direction
        - Climatisation : Compresseur, Condenseur, Évaporateur, Détendeur, Gaz réfrigérant
        - Diagnostic : OBD, Codes défaut, Symptômes, Tests, Outils de diagnostic
        - Entretien : Vidanges, Filtres, Courroies, Bougies, Pneus, Freins
        - Pièces : Identification, Compatibilité, Qualité, Prix, Fournisseurs
        
        FORMAT DE RÉPONSE PROFESSIONNEL:
        - Introduction : Résumé de la question
        - Analyse : Explication technique détaillée
        - Solutions : Étapes concrètes et réalisables
        - Conseils : Recommandations professionnelles
        - Conclusion : Résumé et prochaines étapes
        
        Réponds maintenant de manière professionnelle, précise et complète à la question suivante.
        """
        
        // Structure le message avec système et utilisateur séparés (format OpenAI/DeepSeek)
        let payload: [String: Any] = [
            "model": model,
            "messages": [
                [
                    "role": "system",
                    "content": systemInstruction
                ],
                [
                    "role": "user",
                    "content": message
                ]
            ],
                "temperature": 0.3, // Plus bas pour des réponses plus précises et cohérentes
            "top_p": 0.8, // Réduit pour plus de cohérence
            "max_tokens": 2048, // Augmenté pour des réponses plus complètes
            "stream": false
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: payload, options: [])
        
        #if DEBUG
        print("[DeepSeek] POST \(apiURL) body preview: \(message.prefix(200))")
        #endif
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let http = response as? HTTPURLResponse {
            guard (200...299).contains(http.statusCode) else {
                if let bodyString = String(data: data, encoding: .utf8) {
                    print("[DeepSeek] Erreur HTTP \(http.statusCode): \(bodyString)")
                    throw ChatbotError.apiErrorWithBody(statusCode: http.statusCode, body: bodyString)
                } else {
                    throw ChatbotError.apiError
                }
            }
        }
        
        do {
            let decoded = try JSONDecoder().decode(DeepSeekChatResponse.self, from: data)
            
            // Extraire la réponse du format DeepSeek
            if let firstChoice = decoded.choices.first,
               let message = firstChoice.message,
               let content = message.content,
               !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                let cleanedText = content.trimmingCharacters(in: .whitespacesAndNewlines)
                    #if DEBUG
                print("[DeepSeek] Réponse reçue (\(cleanedText.count) caractères): \(cleanedText.prefix(100))...")
                    #endif
                    return cleanedText
            }
            
            #if DEBUG
            let raw = String(data: data, encoding: .utf8) ?? "<non-utf8>"
            print("[DeepSeek] réponse décodée mais pas de texte trouvé. Raw:\n\(raw.prefix(500))")
            #endif
            return generateFallbackResponse(for: message)
        } catch {
            #if DEBUG
            let raw = String(data: data, encoding: .utf8) ?? "<non-utf8>"
            print("[DeepSeek] Erreur de décodage: \(error). Raw:\n\(raw.prefix(500))")
            #endif
            // En cas d'erreur, retourner une réponse de fallback plutôt que de throw
            return generateFallbackResponse(for: message)
        }
    }
    
    private func generateFallbackResponse(for message: String) -> String {
        let lower = message.lowercased()
        
        // Moteur
        if lower.contains("moteur") || lower.contains("engine") || lower.contains("moteurs") {
            if lower.contains("surchauffe") || lower.contains("chauffe") || lower.contains("température") {
                return "La surchauffe du moteur peut avoir plusieurs causes : niveau de liquide de refroidissement insuffisant, thermostat défectueux, radiateur bouché, ou pompe à eau défaillante. Vérifiez d'abord le niveau du liquide et l'état du radiateur. Si le problème persiste, consultez un mécanicien."
            } else if lower.contains("bruit") || lower.contains("bruits") || lower.contains("claquement") {
                return "Les bruits anormaux du moteur peuvent indiquer plusieurs problèmes : claquements (bielle), sifflements (courroie), ou cognements (détonation). Identifiez d'abord l'origine du bruit (haut/bas du moteur, avant/arrière) et consultez un professionnel pour un diagnostic précis."
            } else if lower.contains("puissance") || lower.contains("perte") || lower.contains("faible") {
                return "Une perte de puissance peut être due à : filtre à air encrassé, bougies usées, injecteurs sales, ou problème de turbo (si diesel). Commencez par vérifier le filtre à air et les bougies. Pour un diagnostic complet, utilisez un outil de diagnostic OBD."
            } else {
                return "Le moteur est le cœur de votre véhicule. Il convertit l'énergie du carburant en mouvement mécanique. Les composants principaux incluent les pistons, les bielles, le vilebrequin, et la culasse. Pour un entretien optimal, respectez les intervalles de vidange d'huile et remplacez les filtres régulièrement."
            }
        }
        
        // Freinage
        else if lower.contains("frein") || lower.contains("brake") || lower.contains("freinage") {
            if lower.contains("bruit") || lower.contains("grincement") || lower.contains("cri") {
                return "Les bruits de freinage (grincements, crissements) indiquent souvent des plaquettes usées ou des disques rayés. Vérifiez l'épaisseur des plaquettes. Si elles font moins de 3mm, remplacez-les immédiatement pour votre sécurité."
            } else if lower.contains("mou") || lower.contains("pédale") || lower.contains("spongieux") {
                return "Une pédale de frein molle peut indiquer : présence d'air dans le circuit, niveau de liquide de frein bas, ou problème de maître-cylindre. Vérifiez d'abord le niveau de liquide. Si le problème persiste, faites purger le circuit de freinage."
            } else if lower.contains("distance") || lower.contains("longue") || lower.contains("efficacité") {
                return "Une distance de freinage accrue peut être due à : plaquettes usées, disques déformés, liquide de frein dégradé, ou problème d'ABS. Vérifiez l'état des plaquettes et des disques. Le liquide de frein doit être changé tous les 2 ans."
            } else {
                return "Le système de freinage est crucial pour votre sécurité. Il comprend les plaquettes, les disques, le liquide de frein, et l'ABS. Vérifiez régulièrement l'épaisseur des plaquettes (minimum 3mm) et le niveau de liquide. Remplacez le liquide tous les 2 ans."
            }
        }
        
        // Transmission
        else if lower.contains("transmission") || lower.contains("boîte") || lower.contains("vitesse") {
            if lower.contains("automatique") || lower.contains("auto") {
                return "Les transmissions automatiques nécessitent un entretien régulier : vidange de l'huile tous les 60 000 km environ. Problèmes courants : à-coups lors des changements (huile usée), fuites (joints défectueux), ou voyant de transmission allumé (diagnostic nécessaire)."
            } else if lower.contains("manuelle") || lower.contains("manuel") {
                return "Pour une boîte manuelle, vérifiez régulièrement le niveau d'huile. Problèmes courants : difficulté à passer les vitesses (embrayage usé), bruits de grincement (synchroniseurs), ou fuites d'huile (joints). L'embrayage se remplace généralement tous les 100 000-150 000 km."
            } else if lower.contains("vibration") || lower.contains("vibre") {
                return "Les vibrations en transmission peuvent venir de : cardans usés, supports de boîte défectueux, ou problème d'embrayage. Identifiez si les vibrations apparaissent à certaines vitesses ou en accélération pour un diagnostic précis."
            } else {
                return "La transmission transmet la puissance du moteur aux roues. Types : manuelle, automatique, CVT, ou à double embrayage. Entretien : vidange d'huile régulière, vérification des niveaux, et remplacement des pièces d'usure (embrayage, cardans)."
            }
        }
        
        // Batterie et électricité
        else if lower.contains("batterie") || lower.contains("battery") || lower.contains("démarrage") || lower.contains("démarre") {
            if lower.contains("ne démarre") || lower.contains("démarre pas") || lower.contains("mort") {
                return "Si votre véhicule ne démarre pas, vérifiez : 1) La batterie (tension > 12.6V), 2) Les bornes (propre et serrées), 3) Le démarreur (clic = batterie faible, rien = démarreur défectueux), 4) Les fusibles. Une batterie se remplace tous les 4-5 ans en moyenne."
            } else if lower.contains("alternateur") {
                return "L'alternateur recharge la batterie et alimente l'électronique. Signes de défaillance : voyant batterie allumé, phares qui faiblissent au ralenti, ou batterie qui se décharge. Testez la tension de charge (13.5-14.5V moteur allumé)."
        } else {
                return "La batterie alimente le démarrage et l'électronique. Durée de vie : 4-5 ans. Vérifiez régulièrement : tension (12.6V minimum), corrosion des bornes, et niveau d'électrolyte (si batterie non étanche). En hiver, la capacité diminue de 30-50%."
            }
        }
        
        // Refroidissement
        else if lower.contains("radiateur") || lower.contains("refroidissement") || lower.contains("liquide") || lower.contains("thermostat") {
            return "Le système de refroidissement maintient la température du moteur. Composants : radiateur, pompe à eau, thermostat, vase d'expansion. Vérifiez régulièrement le niveau de liquide (entre min et max). Remplacez le liquide tous les 2-3 ans. Signes de problème : surchauffe, fuites, ou voyant température."
        }
        
        // Suspension
        else if lower.contains("suspension") || lower.contains("amortisseur") || lower.contains("ressort") {
            return "La suspension assure le confort et la tenue de route. Composants : amortisseurs, ressorts, triangles, biellettes. Signes d'usure : rebonds excessifs, bruits de claquement, usure irrégulière des pneus, ou véhicule qui plonge en freinant. Remplacement recommandé tous les 80 000-100 000 km."
        }
        
        // Pneus
        else if lower.contains("pneu") || lower.contains("pneus") || lower.contains("pression") {
            return "Les pneus sont essentiels pour la sécurité. Vérifiez : pression (mensuellement, selon préconisations constructeur), usure (profondeur minimale 1.6mm), et état général (fissures, hernies). Rotation recommandée tous les 10 000 km. Remplacement selon usure ou âge (max 10 ans)."
        }
        
        // Diagnostic général
        else if lower.contains("problème") || lower.contains("panne") || lower.contains("ne fonctionne") || lower.contains("défaut") {
            return "Pour diagnostiquer un problème, commencez par identifier les symptômes précis : bruits, voyants allumés, comportement anormal. Utilisez un outil de diagnostic OBD pour lire les codes d'erreur. Pour un diagnostic approfondi, consultez un professionnel avec l'équipement adapté."
        }
        
        // Questions générales
        else if lower.contains("entretien") || lower.contains("vidange") || lower.contains("révision") {
            return "L'entretien régulier prolonge la vie de votre véhicule : vidange d'huile (tous les 10 000-15 000 km), filtres (air, huile, carburant), bougies (tous les 30 000-60 000 km), et liquides (frein, refroidissement, direction). Consultez le carnet d'entretien de votre véhicule."
        }
        
        // Réponse par défaut
        else {
            return "Je suis votre assistant spécialisé en mécanique automobile. Je peux vous aider avec : diagnostic de pannes, entretien, pièces détachées, systèmes du véhicule (moteur, freinage, transmission, électricité). Posez-moi une question plus spécifique pour obtenir des informations détaillées."
        }
    }
}

// MARK: - Errors & DeepSeek response structs

enum ChatbotError: Error, LocalizedError {
    case invalidURL
    case apiError
    case invalidResponse
    case apiErrorWithBody(statusCode: Int, body: String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "URL invalide"
        case .apiError: return "Erreur API inconnue"
        case .invalidResponse: return "Réponse invalide"
        case .apiErrorWithBody(let code, let body): return "HTTP \(code): \(body)"
        }
    }
}

// MARK: - DeepSeek Response Model
struct DeepSeekChatResponse: Codable {
    let id: String?
    let object: String?
    let created: Int?
    let model: String?
    let choices: [Choice]
    let usage: Usage?
    
    struct Choice: Codable {
        let index: Int?
        let message: Message?
        let finishReason: String?
        
        enum CodingKeys: String, CodingKey {
            case index
            case message
            case finishReason = "finish_reason"
        }
    }
    
    struct Message: Codable {
        let role: String?
        let content: String?
    }
    
    struct Usage: Codable {
        let promptTokens: Int?
        let completionTokens: Int?
        let totalTokens: Int?
        
        enum CodingKeys: String, CodingKey {
            case promptTokens = "prompt_tokens"
            case completionTokens = "completion_tokens"
            case totalTokens = "total_tokens"
        }
    }
}

// MARK: - Speech helpers

final class VoiceTranscriber: NSObject, ObservableObject {
    @Published var transcript: String = ""
    
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "fr-FR"))
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var isTranscribing = false
    
    func startTranscribing() async throws {
        // Arrêter toute transcription en cours
        if isTranscribing {
            stopTranscribing()
            // Attendre un peu pour que l'arrêt soit complet
            try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconde
        }
        
        guard recognizer?.isAvailable == true else {
            throw VoiceTranscriberError.recognizerUnavailable
        }
        
        // Vérifier les permissions Speech
        let speechStatus = await requestSpeechAuthorization()
        guard speechStatus == .authorized else {
            throw VoiceTranscriberError.authorizationDenied
        }
        
        // Vérifier les permissions Microphone
        let micGranted = await requestMicrophoneAuthorization()
        guard micGranted else {
            throw VoiceTranscriberError.microphoneDenied
        }
        
        // Configurer la session audio de manière sécurisée
        try configureAudioSession()
        
        // Nettoyer l'état précédent
        transcript = ""
        request = nil
        task?.cancel()
        task = nil
        
        // Créer une nouvelle requête
        request = SFSpeechAudioBufferRecognitionRequest()
        guard let request = request else {
            throw VoiceTranscriberError.recognizerUnavailable
        }
        request.shouldReportPartialResults = true
        
        // Configurer l'audio engine de manière sécurisée
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        
        // Retirer tout tap existant
        if inputNode.numberOfInputs > 0 {
        inputNode.removeTap(onBus: 0)
        }
        
        // Installer le nouveau tap
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.request?.append(buffer)
        }
        
        // Préparer et démarrer l'audio engine
        audioEngine.prepare()
        
        do {
        try audioEngine.start()
            isTranscribing = true
        } catch {
            inputNode.removeTap(onBus: 0)
            throw VoiceTranscriberError.audioEngineFailed(error.localizedDescription)
        }
        
        // Démarrer la tâche de reconnaissance
        task = recognizer?.recognitionTask(with: request) { [weak self] result, error in
            guard let self = self else { return }
            
            if let result = result {
                DispatchQueue.main.async {
                    self.transcript = result.bestTranscription.formattedString
                }
                
                // Si la transcription est finale, arrêter
                if result.isFinal {
                    self.stopTranscribing()
                }
            }
            
            if let error = error {
                print("Erreur de reconnaissance vocale: \(error.localizedDescription)")
                DispatchQueue.main.async {
                self.stopTranscribing()
                }
            }
        }
    }
    
    func stopTranscribing() {
        guard isTranscribing else { return }
        
        isTranscribing = false
        
        // Arrêter l'audio engine de manière sécurisée
        if audioEngine.isRunning {
        audioEngine.stop()
        }
        
        // Retirer le tap
        let inputNode = audioEngine.inputNode
        if inputNode.numberOfInputs > 0 {
            inputNode.removeTap(onBus: 0)
        }
        
        // Finaliser la requête
        request?.endAudio()
        request = nil
        
        // Annuler la tâche
        task?.cancel()
        task = nil
        
        // Désactiver la session audio
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            print("Erreur lors de la désactivation de la session audio: \(error.localizedDescription)")
        }
    }
    
    private func requestSpeechAuthorization() async -> SFSpeechRecognizerAuthorizationStatus {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
    }
    
    private func requestMicrophoneAuthorization() async -> Bool {
        // Vérifier d'abord le statut actuel
        let currentStatus = AVAudioSession.sharedInstance().recordPermission
        
        // Si la permission a déjà été refusée, on ne peut pas la redemander directement
        // Il faut rediriger vers les réglages
        if currentStatus == .denied {
            print("Micro refusé ❌")
            return false
        }
        
        // Si la permission n'a jamais été demandée, la demander
        if currentStatus == .undetermined {
            return await withCheckedContinuation { continuation in
                AVAudioSession.sharedInstance().requestRecordPermission { granted in
                    if granted {
                        print("Micro activé ✅")
                    } else {
                        print("Micro refusé ❌")
                    }
                    continuation.resume(returning: granted)
                }
            }
        }
        
        // Si la permission est déjà autorisée
        if currentStatus == .granted {
            print("Micro activé ✅")
        }
        return currentStatus == .granted
    }
    
    private func configureAudioSession() throws {
        let session = AVAudioSession.sharedInstance()
        
        // D'abord désactiver si actif
        if session.isOtherAudioPlaying {
            try session.setActive(false)
        }
        
        // Configurer la catégorie
        try session.setCategory(.record, mode: .measurement, options: [.duckOthers, .allowBluetooth])
        
        // Activer la session
        try session.setActive(true, options: .notifyOthersOnDeactivation)
    }
}

enum VoiceTranscriberError: LocalizedError {
    case authorizationDenied
    case microphoneDenied
    case recognizerUnavailable
    case audioEngineFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .authorizationDenied:
            return "L'autorisation de reconnaissance vocale est nécessaire. Veuillez l'activer dans les réglages."
        case .microphoneDenied:
            return "L'accès au micro est nécessaire pour la dictée. Veuillez l'activer dans les réglages."
        case .recognizerUnavailable:
            return "La reconnaissance vocale est indisponible pour le moment."
        case .audioEngineFailed(let message):
            return "Erreur audio: \(message)"
        }
    }
}

final class VoiceSpeaker: ObservableObject {
    private let synthesizer = AVSpeechSynthesizer()
    
    func speak(_ text: String, locale: String = "fr-FR") {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: locale)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.95
        synthesizer.speak(utterance)
    }
    
    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }
}



