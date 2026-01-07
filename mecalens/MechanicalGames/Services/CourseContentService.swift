//
//  CourseContentService.swift
//  mecaLens1
//
//  Service pour générer et gérer le contenu des cours avec IA
//

import Foundation

@MainActor
class CourseContentService: ObservableObject {
    static let shared = CourseContentService()
    private init() {}
    
    private func getAPIKey() -> String? {
        Bundle.main.object(forInfoDictionaryKey: "DEEPSEEK_API_KEY") as? String
    }
    
    // MARK: - Generate Course Content
    func generateCourseContent(for course: Course) async -> CourseContent? {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            return generateLocalCourseContent(for: course)
        }
        
        let prompt = generateContentPrompt(for: course)
        
        return await callDeepSeekAPI(prompt: prompt, course: course) ?? generateLocalCourseContent(for: course)
    }
    
    // MARK: - Generate Prompt
    private func generateContentPrompt(for course: Course) -> String {
        """
        Tu es un expert en mécanique automobile et en pédagogie. Crée un cours complet et structuré.
        
        COURS: \(course.title)
        Durée: \(course.duration) minutes
        Niveau: \(course.level.rawValue)
        Description: \(course.description)
        
        STRUCTURE REQUISE:
        
        1. INTRODUCTION (3-5 min):
        - Objectifs du cours (3-4 objectifs clairs)
        - Ce que l'apprenant saura faire à la fin (3-4 compétences)
        - Mise en contexte simple et concrète
        
        2. MODULES PÉDAGOGIQUES:
        Pour un cours de \(course.duration) min, crée \(calculateModuleCount(duration: course.duration)) modules adaptés.
        Chaque module doit contenir:
        - Titre du module
        - Contenu pédagogique structuré avec sections (texte, composant, processus, concept)
        - Pour chaque composant: nom, fonction, illustration suggérée, exemple concret
        
        3. QUIZ DE VALIDATION (5-7 min):
        - 5 à 8 questions (QCM et vrai/faux)
        - Réponses correctes avec explications détaillées
        
        4. RÉSUMÉ:
        - Points clés à retenir
        - Prochain cours recommandé
        - Message motivant
        
        IMPORTANT:
        - Contenu adapté au niveau \(course.level.rawValue)
        - Ton pédagogique et clair
        - Exemples concrets et réalistes
        - Pas de jargon inutile
        - Approche progressive
        
        Réponds UNIQUEMENT en JSON avec cette structure exacte:
        {
          "introduction": {
            "objectives": ["...", "..."],
            "learningOutcomes": ["...", "..."],
            "context": "..."
          },
          "modules": [
            {
              "id": "module_1",
              "title": "...",
              "content": [
                {
                  "type": "text|component|process|concept",
                  "title": "...",
                  "content": "...",
                  "illustration": "nom_icone",
                  "example": "..."
                }
              ]
            }
          ],
          "quiz": {
            "questions": [
              {
                "id": "q1",
                "question": "...",
                "type": "multipleChoice|trueFalse",
                "answers": ["...", "..."],
                "correctAnswerIndex": 0,
                "explanation": "..."
              }
            ]
          },
          "summary": {
            "keyPoints": ["...", "..."],
            "nextCourseId": "...",
            "motivationalMessage": "..."
          }
        }
        """
    }
    
    private func calculateModuleCount(duration: Int) -> Int {
        switch duration {
        case 0..<30: return 2
        case 30..<45: return 3
        case 45..<60: return 4
        default: return 5
        }
    }
    
    // MARK: - API Call
    private func callDeepSeekAPI(prompt: String, course: Course) async -> CourseContent? {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else { return nil }
        
        guard let url = URL(string: "https://api.deepseek.com/v1/chat/completions") else { return nil }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30.0
        
        let payload: [String: Any] = [
            "model": "deepseek-chat",
            "messages": [
                ["role": "system", "content": "Tu es un expert en mécanique automobile et pédagogie. Réponds UNIQUEMENT en JSON valide, sans texte supplémentaire."],
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.7,
            "max_tokens": 4000
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) {
                struct DeepSeekResponse: Codable {
                    let choices: [Choice]
                    struct Choice: Codable {
                        let message: Message
                    }
                    struct Message: Codable {
                        let content: String
                    }
                }
                
                let decoded = try JSONDecoder().decode(DeepSeekResponse.self, from: data)
                let contentString = decoded.choices.first?.message.content ?? ""
                
                // Nettoyer le JSON (enlever markdown si présent)
                let cleanedJSON = contentString
                    .replacingOccurrences(of: "```json", with: "")
                    .replacingOccurrences(of: "```", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                
                if let jsonData = cleanedJSON.data(using: .utf8) {
                    var courseContent = try JSONDecoder().decode(CourseContent.self, from: jsonData)
                    courseContent.courseId = course.id
                    return courseContent
                }
            }
        } catch {
            print("Erreur API DeepSeek pour génération cours: \(error)")
        }
        
        return nil
    }
    
    // MARK: - Fallback Local Content
    private func generateLocalCourseContent(for course: Course) -> CourseContent {
        switch course.id {
        case "engine_basics":
            return getEngineBasicsContent()
        case "braking_system":
            return getBrakingSystemContent()
        case "fuel_injection":
            return getFuelInjectionContent()
        case "advanced_diagnostics":
            return getAdvancedDiagnosticsContent()
        case "car_electrical":
            return getCarElectricalContent()
        default:
            return getGenericCourseContent(for: course)
        }
    }
    
    private func getEngineBasicsContent() -> CourseContent {
        CourseContent(
            courseId: "engine_basics",
            introduction: CourseContent.CourseIntroduction(
                objectives: [
                    "Comprendre ce qu'est un moteur thermique et son rôle",
                    "Identifier les composants principaux d'un moteur",
                    "Expliquer le cycle de fonctionnement à 4 temps",
                    "Maîtriser les notions de base (cylindrée, puissance, couple)"
                ],
                learningOutcomes: [
                    "Vous pourrez expliquer le fonctionnement d'un moteur à un novice",
                    "Vous saurez identifier les principaux composants sous le capot",
                    "Vous comprendrez pourquoi votre voiture consomme du carburant",
                    "Vous pourrez lire et comprendre les caractéristiques d'un moteur"
                ],
                context: "Le moteur est le cœur de votre véhicule. Sans lui, votre voiture ne pourrait pas avancer d'un centimètre. Pensez à votre dernière utilisation de voiture : c'est le moteur qui transforme l'essence ou le diesel en mouvement. Aujourd'hui, nous allons décortiquer ce miracle mécanique pour comprendre comment votre voiture prend vie."
            ),
            modules: [
                CourseContent.CourseModule(
                    id: "module_1",
                    title: "Qu'est-ce qu'un moteur thermique ?",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Définition",
                            content: "Un moteur thermique est une machine qui transforme l'énergie thermique (chaleur) en énergie mécanique (mouvement). Dans une voiture, cette chaleur provient de la combustion d'un mélange air-carburant dans les cylindres.",
                            illustration: "engine.fill",
                            example: "Imaginez une bougie qui explose contrôlée, encore et encore, pour pousser un piston qui fait tourner les roues de votre voiture."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .concept,
                            title: "Rôle dans le véhicule",
                            content: "Le moteur est le générateur d'énergie de votre véhicule. Il transforme le carburant en mouvement rotatif qui est transmis aux roues via la transmission. Sans moteur, aucune énergie, aucun mouvement.",
                            illustration: "car.fill",
                            example: "C'est comme le cœur dans votre corps : il pompe l'énergie (sang/carburant) pour faire fonctionner tout le reste."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Essence vs Diesel",
                            content: "Les deux types principaux diffèrent par leur mode d'allumage : essence utilise une étincelle (bougie), diesel utilise la compression. L'essence est plus réactive, le diesel plus économique et robuste.",
                            illustration: "fuelpump.fill",
                            example: nil
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_2",
                    title: "Les composants principaux",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Bloc moteur",
                            content: "C'est la structure principale qui contient tous les autres composants. Une grande pièce de métal solide qui résiste aux explosions internes.",
                            illustration: "square.fill",
                            example: "Comme les fondations d'une maison, tout est construit dessus."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Pistons",
                            content: "Cylindres métalliques qui se déplacent de haut en bas dans les cylindres. Ils sont poussés par l'explosion et compressent le mélange air-carburant.",
                            illustration: "circle.fill",
                            example: "Comme un piston de seringue : il pousse et aspire pour créer du mouvement."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Vilebrequin",
                            content: "Transforme le mouvement linéaire des pistons en rotation. C'est lui qui transmet finalement la puissance aux roues.",
                            illustration: "arrow.triangle.2.circlepath",
                            example: "Comme les pédales d'un vélo : votre mouvement de haut en bas devient une rotation de la roue."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Soupapes",
                            content: "Petites portes qui s'ouvrent et se ferment pour laisser entrer l'air/carburant (admission) et sortir les gaz brûlés (échappement).",
                            illustration: "arrow.up.circle.fill",
                            example: "Comme les valves d'un cœur : elles contrôlent le flux d'entrée et de sortie."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Bougie d'allumage",
                            content: "Génère l'étincelle qui enflamme le mélange air-essence. Sans elle, pas d'explosion, pas de mouvement.",
                            illustration: "bolt.fill",
                            example: "Comme un briquet qui enflamme le gaz : une petite étincelle qui crée une grande explosion."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_3",
                    title: "Le cycle à 4 temps",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .process,
                            title: "Temps 1 : Admission",
                            content: "Le piston descend, la soupape d'admission s'ouvre. Le mélange air-carburant entre dans le cylindre.",
                            illustration: "arrow.down.circle.fill",
                            example: "Comme inspirer de l'air avant de souffler une bougie."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .process,
                            title: "Temps 2 : Compression",
                            content: "Le piston remonte, les soupapes se ferment. Le mélange est comprimé, prêt à exploser.",
                            illustration: "arrow.up.circle.fill",
                            example: "Comme comprimer un ressort : plus on compresse, plus l'énergie est stockée."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .process,
                            title: "Temps 3 : Explosion",
                            content: "La bougie crée l'étincelle, le mélange explose. Le piston est violemment poussé vers le bas, créant la puissance.",
                            illustration: "flame.fill",
                            example: "Comme une explosion contrôlée qui pousse le piston : c'est ici que naît la puissance."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .process,
                            title: "Temps 4 : Échappement",
                            content: "Le piston remonte, la soupape d'échappement s'ouvre. Les gaz brûlés sont expulsés, prêts pour un nouveau cycle.",
                            illustration: "wind",
                            example: "Comme expirer : on rejette ce qui a été utilisé pour faire place au neuf."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_4",
                    title: "Notions de base",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .concept,
                            title: "Cylindrée",
                            content: "Volume total de tous les cylindres. Plus elle est grande, plus le moteur peut brûler de carburant, donc plus de puissance. Exprimée en litres (L) ou centimètres cubes (cc).",
                            illustration: "ruler.fill",
                            example: "Un moteur 1.6L a 4 cylindres de 0.4L chacun. C'est comme comparer un verre d'eau (petit moteur) à une bouteille (gros moteur)."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .concept,
                            title: "Puissance",
                            content: "Quantité d'énergie que le moteur peut produire à un instant donné. Exprimée en chevaux (ch) ou kilowatts (kW). Détermine l'accélération et la vitesse maximale.",
                            illustration: "gauge.high",
                            example: "Un moteur de 100ch peut pousser votre voiture plus fort qu'un moteur de 60ch. C'est la différence entre pousser une poussette (facile) et pousser une voiture (difficile)."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .concept,
                            title: "Couple",
                            content: "Force de rotation du moteur. Détermine la capacité à tirer, accélérer et grimper. Très important pour les départs et les côtes. Exprimé en Newton-mètres (Nm).",
                            illustration: "arrow.triangle.swap",
                            example: "Le couple, c'est comme la force de vos bras quand vous tournez une clé : plus de couple = plus de force pour tourner même quelque chose de résistant."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .concept,
                            title: "Régime moteur",
                            content: "Nombre de tours que fait le vilebrequin par minute (tours/min ou tr/min). Plus le régime est élevé, plus le moteur tourne vite. La zone optimale se situe généralement entre 2000 et 4000 tr/min.",
                            illustration: "speedometer",
                            example: "Comme la fréquence cardiaque : un cœur qui bat trop vite fatigue, trop lent n'est pas efficace. Le moteur a sa zone de confort aussi."
                        )
                    ]
                )
            ],
            quiz: CourseContent.CourseQuiz(
                questions: [
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q1",
                        question: "Quel est le rôle principal d'un moteur thermique ?",
                        type: .multipleChoice,
                        answers: [
                            "Transformer la chaleur en mouvement",
                            "Refroidir le véhicule",
                            "Alimenter l'électronique",
                            "Contrôler les freins"
                        ],
                        correctAnswerIndex: 0,
                        explanation: "Exactement ! Un moteur thermique transforme l'énergie thermique (chaleur de la combustion) en énergie mécanique (mouvement des pistons puis des roues)."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q2",
                        question: "Combien de temps compte un cycle complet d'un moteur à 4 temps ?",
                        type: .multipleChoice,
                        answers: [
                            "2 temps",
                            "3 temps",
                            "4 temps",
                            "6 temps"
                        ],
                        correctAnswerIndex: 2,
                        explanation: "Correct ! Un moteur à 4 temps effectue 4 mouvements distincts : admission, compression, explosion (ou détente) et échappement."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q3",
                        question: "Le vilebrequin transforme le mouvement linéaire en mouvement rotatif.",
                        type: .trueFalse,
                        answers: ["Vrai", "Faux"],
                        correctAnswerIndex: 0,
                        explanation: "Parfait ! Le vilebrequin est l'élément central qui convertit le mouvement de va-et-vient des pistons en rotation qui entraîne les roues."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q4",
                        question: "Quel composant génère l'étincelle dans un moteur essence ?",
                        type: .multipleChoice,
                        answers: [
                            "L'injecteur",
                            "La bougie d'allumage",
                            "La soupape",
                            "Le piston"
                        ],
                        correctAnswerIndex: 1,
                        explanation: "Exactement ! La bougie d'allumage crée l'étincelle qui enflamme le mélange air-essence dans un moteur essence."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q5",
                        question: "La cylindrée mesure la puissance du moteur.",
                        type: .trueFalse,
                        answers: ["Vrai", "Faux"],
                        correctAnswerIndex: 1,
                        explanation: "Non, la cylindrée mesure le volume des cylindres, pas directement la puissance. Un moteur peut avoir une grande cylindrée mais peu de puissance, ou l'inverse selon sa technologie."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q6",
                        question: "Dans quel ordre se déroule le cycle à 4 temps ?",
                        type: .multipleChoice,
                        answers: [
                            "Compression, Admission, Explosion, Échappement",
                            "Admission, Compression, Explosion, Échappement",
                            "Explosion, Admission, Compression, Échappement",
                            "Échappement, Admission, Compression, Explosion"
                        ],
                        correctAnswerIndex: 1,
                        explanation: "Parfait ! L'ordre correct est : 1) Admission du mélange, 2) Compression, 3) Explosion (détente), 4) Échappement des gaz brûlés."
                    )
                ]
            ),
            summary: CourseContent.CourseSummary(
                keyPoints: [
                    "Un moteur thermique transforme la chaleur en mouvement",
                    "Les composants principaux travaillent ensemble dans un cycle à 4 temps",
                    "Cylindrée, puissance, couple et régime sont des caractéristiques clés",
                    "Chaque composant a un rôle précis et essentiel"
                ],
                nextCourseId: "braking_system",
                motivationalMessage: "Félicitations ! Vous maîtrisez maintenant les bases du moteur. Vous êtes prêt à comprendre comment votre voiture fonctionne. Le prochain cours vous apprendra le système de freinage, tout aussi important pour votre sécurité !"
            ),
            videos: [
                CourseContent.CourseVideo(
                    id: "video_1",
                    title: "Fonctionnement moteur 4 temps",
                    youtubeId: "2H_2U8NW1R0",
                    description: "Animation détaillée du cycle à 4 temps d'un moteur essence",
                    duration: "5:30"
                ),
                CourseContent.CourseVideo(
                    id: "video_2",
                    title: "Les composants d'un moteur",
                    youtubeId: "QOYg2zct8xE",
                    description: "Explication visuelle de tous les composants principaux",
                    duration: "8:15"
                )
            ]
        )
    }
    
    // MARK: - Braking System Course
    private func getBrakingSystemContent() -> CourseContent {
        CourseContent(
            courseId: "braking_system",
            introduction: CourseContent.CourseIntroduction(
                objectives: [
                    "Comprendre le rôle et l'importance du système de freinage",
                    "Identifier les différents types de freins et leurs composants",
                    "Expliquer le fonctionnement du freinage hydraulique",
                    "Reconnaître les signes d'usure et de panne des freins"
                ],
                learningOutcomes: [
                    "Vous saurez identifier les composants de votre système de freinage",
                    "Vous comprendrez pourquoi il faut vérifier régulièrement les freins",
                    "Vous pourrez reconnaître les signaux d'alarme d'usure",
                    "Vous saurez expliquer le rôle de chaque élément du système"
                ],
                context: "Les freins sont votre système de sécurité n°1. À chaque fois que vous appuyez sur la pédale, une série complexe de composants hydrauliques et mécaniques transforme votre intention en arrêt du véhicule. Sans freins fonctionnels, vous ne pourriez pas contrôler votre véhicule. Ce cours vous apprendra tout ce qu'il faut savoir sur ce système vital."
            ),
            modules: [
                CourseContent.CourseModule(
                    id: "module_1",
                    title: "Rôle et importance du freinage",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .concept,
                            title: "Pourquoi freiner ?",
                            content: "Le système de freinage convertit l'énergie cinétique (mouvement) du véhicule en énergie thermique (chaleur) via le frottement. C'est la seule façon sûre d'arrêter un véhicule en mouvement.",
                            illustration: "stop.circle.fill",
                            example: "Imaginez que vous roulez à 50 km/h. Pour vous arrêter, il faut dissiper toute cette énergie. Les freins le font en frottant des matériaux résistants contre les roues en rotation."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Sécurité avant tout",
                            content: "Un système de freinage défaillant est extrêmement dangereux. La distance de freinage augmente, la capacité de contrôle diminue. Une vérification régulière est essentielle.",
                            illustration: "exclamationmark.triangle.fill",
                            example: "Si vos freins sont usés, au lieu de vous arrêter en 30 mètres, il vous faudra peut-être 60 mètres. La différence peut être celle entre un accident et une sécurité."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_2",
                    title: "Types de freins : Disque vs Tambour",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Freins à disque",
                            content: "Système moderne le plus répandu. Un disque métallique tourne avec la roue, et des plaquettes sont pressées contre lui par un étrier hydraulique. Meilleure dissipation de chaleur, performance supérieure.",
                            illustration: "circle.grid.hex.fill",
                            example: "Comme un tournevis qui serre une pince : l'étrier serre les plaquettes contre le disque, créant un frottement intense."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Freins à tambour",
                            content: "Système plus ancien, encore utilisé sur les roues arrière. Des mâchoires (garnitures) s'écartent contre l'intérieur d'un tambour. Moins efficace mais moins cher, surtout pour l'arrière.",
                            illustration: "circle.fill",
                            example: "Comme ouvrir un parapluie dans un espace fermé : les mâchoires s'écartent contre les parois du tambour."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Quand utiliser quoi ?",
                            content: "Les freins avant supportent 70% de la charge de freinage. On privilégie donc les disques à l'avant. L'arrière peut utiliser des tambours sur les véhicules économiques.",
                            illustration: nil,
                            example: "Sur une voiture moderne, vous trouverez généralement des disques à l'avant et parfois des tambours à l'arrière."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_3",
                    title: "Les composants essentiels",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Plaquettes de frein",
                            content: "Pièces de friction qui entrent en contact avec le disque. Se composent d'une armature métallique et d'un matériau de friction. S'usent avec le temps et doivent être remplacées régulièrement.",
                            illustration: "square.fill",
                            example: "Comme la gomme d'un crayon : elle s'use à force de frotter. Quand elle est trop usée, elle ne fonctionne plus correctement."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Disques de frein",
                            content: "Disques métalliques rotatifs fixés aux roues. Résistent à des températures extrêmes (jusqu'à 600°C). Peuvent se déformer s'ils surchauffent. Vérification visuelle de l'épaisseur et de l'état.",
                            illustration: "circle.hexagongrid.fill",
                            example: "Comme les roues d'un vélo : ils tournent avec la roue et doivent rester droits et lisses pour bien fonctionner."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Étriers de frein",
                            content: "Composants hydrauliques qui pressent les plaquettes contre les disques. Contiennent des pistons actionnés par la pression hydraulique. Doivent être étanches et sans fuite.",
                            illustration: "hand.raised.fill",
                            example: "Comme une pince géante actionnée par un fluide : quand vous appuyez sur la pédale, l'étrier serre automatiquement."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Maître-cylindre",
                            content: "Le cœur du système hydraulique. Transforme la pression de votre pied sur la pédale en pression hydraulique qui se propage dans tout le circuit. Contient le réservoir de liquide de frein.",
                            illustration: "drop.fill",
                            example: "Comme une pompe à vélo : vous appuyez sur la pédale, cela crée de la pression qui se transmet partout."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Liquide de frein",
                            content: "Liquide spécial incompressible qui transmet la pression. Hygroscopique (absorbe l'humidité), doit être remplacé tous les 2-3 ans. Niveau à vérifier régulièrement.",
                            illustration: "drop.fill",
                            example: "Comme le sang dans votre corps : il transmet la force de votre action jusqu'aux extrémités."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_4",
                    title: "Fonctionnement hydraulique",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .process,
                            title: "Le principe hydraulique",
                            content: "Quand vous appuyez sur la pédale, vous poussez un piston dans le maître-cylindre. Ce piston comprime le liquide de frein, qui étant incompressible, transmet cette pression instantanément à tous les étriers via des conduites.",
                            illustration: "arrow.right.circle.fill",
                            example: "Comme appuyer sur une seringue fermée : la pression se propage immédiatement dans tout le liquide."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .process,
                            title: "Amplification de la force",
                            content: "Le système hydraulique amplifie votre force. La surface du piston de l'étrier est plus grande que celle du maître-cylindre. Donc la force exercée sur les plaquettes est plusieurs fois supérieure à celle de votre pied.",
                            illustration: "arrow.up.circle.fill",
                            example: "Si vous appuyez avec 10 kg de force, le système peut générer 100 kg de force sur les plaquettes grâce à l'amplification hydraulique."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Double circuit de sécurité",
                            content: "Tous les véhicules modernes ont deux circuits hydrauliques séparés (avant/arrière ou diagonaux). Si un circuit fuit, l'autre continue de fonctionner, permettant encore de freiner.",
                            illustration: "square.stack.3d.fill",
                            example: "Comme avoir deux freins indépendants : si l'un casse, l'autre prend le relais pour votre sécurité."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_5",
                    title: "ABS et systèmes avancés",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .concept,
                            title: "L'ABS (Anti-Blocage)",
                            content: "Système qui évite le blocage des roues lors d'un freinage d'urgence. Des capteurs détectent quand une roue se bloque, et le système relâche brièvement la pression sur cette roue. Permet de garder le contrôle directionnel.",
                            illustration: "exclamationmark.shield.fill",
                            example: "Sans ABS, si vous freinez fort, les roues se bloquent et vous glissez comme sur la glace. Avec ABS, vous gardez le contrôle de la direction."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "L'ESP (Stabilisation)",
                            content: "Système qui freine individuellement chaque roue pour corriger une perte de contrôle. Si vous commencez à déraper, l'ESP freine la roue appropriée pour vous remettre sur la bonne trajectoire.",
                            illustration: "arrow.triangle.swap",
                            example: "Comme un parachute qui corrige automatiquement votre direction si vous déviez : l'ESP intervient automatiquement."
                        )
                    ]
                )
            ],
            quiz: CourseContent.CourseQuiz(
                questions: [
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q1",
                        question: "Quel composant transforme la pression du pied en pression hydraulique ?",
                        type: .multipleChoice,
                        answers: ["L'étrier", "Le maître-cylindre", "Le disque", "La plaquette"],
                        correctAnswerIndex: 1,
                        explanation: "Exactement ! Le maître-cylindre est le composant central qui convertit la force mécanique de votre pied en pression hydraulique."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q2",
                        question: "Les freins à disque sont généralement utilisés à l'avant car ils supportent 70% de la charge de freinage.",
                        type: .trueFalse,
                        answers: ["Vrai", "Faux"],
                        correctAnswerIndex: 0,
                        explanation: "Oui, c'est vrai ! Les freins avant supportent la majorité de la charge lors du freinage, d'où l'importance de leur qualité."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q3",
                        question: "Quel est le rôle du liquide de frein ?",
                        type: .multipleChoice,
                        answers: ["Refroidir les freins", "Transmettre la pression hydraulique", "Lubrifier les composants", "Protéger contre la rouille"],
                        correctAnswerIndex: 1,
                        explanation: "Le liquide de frein est incompressible et transmet la pression de la pédale jusqu'aux étriers. Sans lui, le système ne fonctionnerait pas."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q4",
                        question: "L'ABS empêche les roues de se bloquer lors d'un freinage d'urgence.",
                        type: .trueFalse,
                        answers: ["Vrai", "Faux"],
                        correctAnswerIndex: 0,
                        explanation: "Exactement ! L'ABS (Anti-Blocage) détecte le blocage et relâche brièvement la pression pour maintenir le contrôle directionnel."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q5",
                        question: "Les plaquettes de frein doivent être remplacées :",
                        type: .multipleChoice,
                        answers: ["Jamais, elles sont éternelles", "Uniquement en cas de panne", "Régulièrement selon l'usure", "Seulement à l'avant"],
                        correctAnswerIndex: 2,
                        explanation: "Les plaquettes s'usent avec le temps et l'usage. Il faut les vérifier régulièrement et les remplacer avant qu'elles ne soient complètement usées pour votre sécurité."
                    )
                ]
            ),
            summary: CourseContent.CourseSummary(
                keyPoints: [
                    "Le système de freinage convertit l'énergie cinétique en chaleur via le frottement",
                    "Deux types principaux : disques (modernes, efficaces) et tambours (économiques)",
                    "Le système hydraulique amplifie la force et transmet la pression instantanément",
                    "Vérification régulière essentielle pour la sécurité"
                ],
                nextCourseId: "fuel_injection",
                motivationalMessage: "Excellent travail ! Vous comprenez maintenant l'un des systèmes les plus critiques de votre véhicule. Le prochain cours vous initiera aux systèmes d'injection modernes."
            ),
            videos: [
                CourseContent.CourseVideo(
                    id: "video_1",
                    title: "Comment fonctionnent les freins",
                    youtubeId: "5-Mjf0m2oK4",
                    description: "Explication détaillée du fonctionnement des freins à disque et à tambour",
                    duration: "10:22"
                ),
                CourseContent.CourseVideo(
                    id: "video_2",
                    title: "Remplacement de plaquettes de frein",
                    youtubeId: "8VlGHjUJ1lE",
                    description: "Tutoriel pratique pour changer les plaquettes de frein",
                    duration: "12:45"
                ),
                CourseContent.CourseVideo(
                    id: "video_3",
                    title: "Fonctionnement de l'ABS",
                    youtubeId: "2VZQ4lVhXg4",
                    description: "Animation expliquant le système anti-blocage des roues",
                    duration: "6:18"
                )
            ]
        )
    }
    
    // MARK: - Fuel Injection Course
    private func getFuelInjectionContent() -> CourseContent {
        CourseContent(
            courseId: "fuel_injection",
            introduction: CourseContent.CourseIntroduction(
                objectives: [
                    "Comprendre la différence entre carburateur et injection",
                    "Identifier les types d'injection moderne",
                    "Connaître les composants du système d'injection",
                    "Analyser l'impact sur consommation et pollution"
                ],
                learningOutcomes: [
                    "Vous saurez expliquer pourquoi l'injection a remplacé le carburateur",
                    "Vous comprendrez les différents types d'injection (indirecte, directe)",
                    "Vous pourrez identifier les composants principaux du système",
                    "Vous saurez diagnostiquer des problèmes d'injection courants"
                ],
                context: "Depuis les années 1980, l'injection électronique a progressivement remplacé les carburateurs. Pourquoi ? Plus de précision, moins de consommation, moins de pollution. Votre moteur moderne est une merveille de précision qui dose exactement la bonne quantité de carburant au bon moment. Découvrons comment cela fonctionne."
            ),
            modules: [
                CourseContent.CourseModule(
                    id: "module_1",
                    title: "Du carburateur à l'injection",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .concept,
                            title: "Le carburateur : l'ancêtre",
                            content: "Système mécanique simple qui mélange air et carburant par aspiration. Le moteur aspire l'air, qui passe dans le carburateur et entraîne le carburant. Simple mais peu précis, sensible aux conditions atmosphériques, polluant.",
                            illustration: "wind",
                            example: "Comme un pulvérisateur de jardin : l'air qui passe aspire le liquide, mais la quantité n'est jamais parfaitement contrôlée."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Pourquoi l'injection a gagné",
                            content: "L'injection électronique contrôle précisément la quantité de carburant selon les conditions (température, charge, régime). Résultat : -20% de consommation, -80% de pollution, meilleure performance. L'injection est la norme depuis les années 2000.",
                            illustration: "gauge.with.dots.needle",
                            example: "C'est la différence entre verser du carburant à la main (carburateur) et utiliser une balance de précision (injection électronique)."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_2",
                    title: "Types d'injection",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Injection indirecte",
                            content: "Le carburant est injecté dans la tubulure d'admission, avant la soupape. Se mélange avec l'air avant d'entrer dans le cylindre. Plus simple, moins cher, standard sur les moteurs essence classiques.",
                            illustration: "arrow.down.circle.fill",
                            example: "Comme verser du sirop dans un verre avant d'ajouter l'eau : tout se mélange avant d'entrer."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Injection directe",
                            content: "Le carburant est injecté directement dans le cylindre, sous haute pression. Permet un meilleur contrôle, moins de consommation, plus de puissance. Standard sur les moteurs modernes essence et diesel.",
                            illustration: "arrow.down.circle",
                            example: "Comme injecter directement dans le cœur : plus précis, plus efficace, mais plus complexe."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Essence vs Diesel",
                            content: "Les moteurs diesel fonctionnent toujours en injection directe (nécessité de haute pression). Les moteurs essence modernes adoptent aussi l'injection directe pour l'efficacité. L'injection indirecte reste sur les moteurs essence d'entrée de gamme.",
                            illustration: "fuelpump.fill",
                            example: "Diesel = toujours directe (nécessité). Essence moderne = de plus en plus directe (efficacité)."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_3",
                    title: "Les composants du système",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Injecteurs",
                            content: "Valves électriques précises qui s'ouvrent et se ferment en millisecondes pour pulvériser le carburant. Contrôlés par le calculateur moteur (ECU). Un injecteur par cylindre. Doivent rester propres.",
                            illustration: "drop.fill",
                            example: "Comme un robinet ultra-précis qui s'ouvre exactement le temps nécessaire pour verser la quantité parfaite."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Pompe à carburant",
                            content: "Pompe électrique qui aspire le carburant du réservoir et l'amène sous pression jusqu'à la rampe d'injection. Généralement dans le réservoir. Pression constante nécessaire.",
                            illustration: "arrow.up.circle.fill",
                            example: "Comme une pompe à eau qui maintient une pression constante dans le réseau."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Rampe d'injection",
                            content: "Conduit sous pression qui distribue le carburant à tous les injecteurs. Maintient une pression constante pour un dosage précis. Peut avoir un régulateur de pression.",
                            illustration: "square.stack.3d.fill",
                            example: "Comme une conduite principale qui alimente plusieurs robinets, tous à la même pression."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Filtre à carburant",
                            content: "Filtre qui élimine les impuretés du carburant avant qu'il n'atteigne les injecteurs. Les injecteurs ont des orifices très fins (0,1 mm), donc toute impureté les bouche. Remplacement périodique essentiel.",
                            illustration: "line.horizontal.3.decrease.circle.fill",
                            example: "Comme un filtre à café : il retient les particules pour que seul le carburant pur passe."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Calculateur (ECU)",
                            content: "Cerveau électronique qui calcule en temps réel la quantité de carburant nécessaire selon : régime, charge, température, position accélérateur, etc. Envoie des signaux électriques aux injecteurs.",
                            illustration: "cpu.fill",
                            example: "Comme un chef cuisinier qui ajuste les ingrédients selon chaque situation : le calculateur ajuste le carburant en permanence."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_4",
                    title: "Impact consommation et pollution",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .concept,
                            title: "Consommation optimisée",
                            content: "L'injection électronique dose précisément la quantité nécessaire, sans gaspillage. Résultat : -15 à -30% de consommation par rapport à un carburateur. Adaptation automatique aux conditions de conduite.",
                            illustration: "gauge.with.dots.needle.67percent",
                            example: "Comme mesurer précisément les ingrédients au gramme près au lieu de verser à l'estimation : moins de gaspillage."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Réduction de pollution",
                            content: "Combustion plus complète = moins de gaz imbrûlés. L'injection moderne peut réduire les émissions de 80% par rapport à un carburateur. Essentiel pour respecter les normes anti-pollution.",
                            illustration: "leaf.fill",
                            example: "Si le carburateur brûle 80% du carburant, l'injection peut en brûler 98%. Moins de déchets = moins de pollution."
                        )
                    ]
                )
            ],
            quiz: CourseContent.CourseQuiz(
                questions: [
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q1",
                        question: "Quel est le principal avantage de l'injection par rapport au carburateur ?",
                        type: .multipleChoice,
                        answers: ["Coût moins élevé", "Précision du dosage", "Simplicité mécanique", "Rapidité d'installation"],
                        correctAnswerIndex: 1,
                        explanation: "L'injection électronique permet un dosage beaucoup plus précis du carburant, ce qui réduit la consommation et les émissions."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q2",
                        question: "Dans l'injection directe, le carburant est injecté dans le cylindre.",
                        type: .trueFalse,
                        answers: ["Vrai", "Faux"],
                        correctAnswerIndex: 0,
                        explanation: "Exactement ! L'injection directe injecte le carburant directement dans le cylindre, contrairement à l'injection indirecte qui injecte dans la tubulure d'admission."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q3",
                        question: "Que se passe-t-il si un injecteur est bouché ?",
                        type: .multipleChoice,
                        answers: ["Rien, le moteur continue normalement", "Le cylindre concerné ne fonctionne plus correctement", "Le moteur consomme moins", "La pression augmente"],
                        correctAnswerIndex: 1,
                        explanation: "Un injecteur bouché signifie que le cylindre ne reçoit pas de carburant ou en reçoit moins. Le moteur tourne irrégulièrement, perte de puissance."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q4",
                        question: "Le filtre à carburant protège les injecteurs des impuretés.",
                        type: .trueFalse,
                        answers: ["Vrai", "Faux"],
                        correctAnswerIndex: 0,
                        explanation: "Oui, le filtre à carburant est essentiel car les injecteurs ont des orifices très fins qui se bouchent facilement avec les impuretés."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q5",
                        question: "Quel composant calcule la quantité de carburant à injecter ?",
                        type: .multipleChoice,
                        answers: ["La pompe à carburant", "Le calculateur (ECU)", "La rampe d'injection", "Le filtre"],
                        correctAnswerIndex: 1,
                        explanation: "Le calculateur (ECU) est le cerveau électronique qui analyse toutes les données (régime, charge, température) et commande les injecteurs."
                    )
                ]
            ),
            summary: CourseContent.CourseSummary(
                keyPoints: [
                    "L'injection électronique a remplacé le carburateur pour plus de précision",
                    "Deux types : indirecte (simple) et directe (efficace)",
                    "Les injecteurs doivent rester propres pour fonctionner correctement",
                    "Impact majeur : -20% consommation, -80% pollution"
                ],
                nextCourseId: "advanced_diagnostics",
                motivationalMessage: "Bravo ! Vous maîtrisez maintenant les systèmes d'injection modernes. Vous comprenez pourquoi votre voiture consomme moins qu'avant. Le prochain cours vous initiera au diagnostic avancé."
            ),
            videos: [
                CourseContent.CourseVideo(
                    id: "video_1",
                    title: "Carburateur vs Injection",
                    youtubeId: "QOYg2zct8xE",
                    description: "Comparaison détaillée entre carburateur et injection électronique",
                    duration: "9:15"
                ),
                CourseContent.CourseVideo(
                    id: "video_2",
                    title: "Fonctionnement des injecteurs",
                    youtubeId: "8VlGHjUJ1lE",
                    description: "Animation du fonctionnement d'un injecteur électronique",
                    duration: "7:30"
                ),
                CourseContent.CourseVideo(
                    id: "video_3",
                    title: "Diagnostic d'injecteur défectueux",
                    youtubeId: "2VZQ4lVhXg4",
                    description: "Comment identifier et réparer un injecteur qui ne fonctionne plus",
                    duration: "14:20"
                )
            ]
        )
    }
    
    // MARK: - Advanced Diagnostics Course
    private func getAdvancedDiagnosticsContent() -> CourseContent {
        CourseContent(
            courseId: "advanced_diagnostics",
            introduction: CourseContent.CourseIntroduction(
                objectives: [
                    "Maîtriser une méthodologie de diagnostic professionnel",
                    "Apprendre à lire et interpréter les symptômes",
                    "Comprendre les codes défauts OBD",
                    "Développer un raisonnement logique de diagnostic"
                ],
                learningOutcomes: [
                    "Vous saurez établir un diagnostic structuré",
                    "Vous comprendrez comment utiliser une valise diagnostic",
                    "Vous pourrez analyser les symptômes de manière logique",
                    "Vous saurez distinguer les causes primaires des effets secondaires"
                ],
                context: "Le diagnostic automobile moderne est une science. Un même symptôme peut avoir des dizaines de causes possibles. Comment faire la différence ? En suivant une méthode logique, en analysant les symptômes, en utilisant les outils modernes (OBD, valise), et en raisonnant de cause à effet. Ce cours vous initie aux techniques des professionnels."
            ),
            modules: [
                CourseContent.CourseModule(
                    id: "module_1",
                    title: "Méthodologie de diagnostic",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .process,
                            title: "L'approche systématique",
                            content: "1) Collecter les symptômes (bruit, fumée, voyant, comportement). 2) Reproduire le problème. 3) Utiliser les outils de diagnostic (OBD, tests). 4) Établir des hypothèses. 5) Tester méthodiquement chaque hypothèse. 6) Identifier la cause racine.",
                            illustration: "list.bullet.clipboard.fill",
                            example: "Comme un médecin : il écoute vos symptômes, vous examine, fait des tests, et établit un diagnostic avant de traiter."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .concept,
                            title: "Cause racine vs symptôme",
                            content: "Ne traitez jamais que le symptôme. Un voyant qui clignote est un symptôme, pas la cause. La cause peut être une bougie défectueuse, mais le problème réel peut être une pompe à essence défaillante qui empêche la combustion. Il faut remonter à la source.",
                            illustration: "magnifyingglass",
                            example: "Si vous avez mal à la tête (symptôme), prenez un cachet (traiter le symptôme). Mais si c'est à cause de la déshydratation (cause), buvez de l'eau (traiter la cause)."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_2",
                    title: "Lecture des symptômes",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Les bruits",
                            content: "Bruit métallique = problème mécanique (piston, bielle). Bruit de cliquetis = allumage prématuré ou problème de distribution. Grincement = courroie ou freins. Sifflement = fuite d'air/vapeur. Chaque bruit est un indice.",
                            illustration: "waveform.path",
                            example: "Comme identifier un instrument de musique à l'oreille : chaque son a sa signification."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "La fumée",
                            content: "Fumée blanche = eau dans la combustion (joint de culasse). Fumée bleue = huile brûlée (segments usés). Fumée noire = excès de carburant (injection défectueuse). La couleur et l'odeur sont des indices précieux.",
                            illustration: "cloud.fill",
                            example: "Comme un détective qui analyse la fumée d'un incendie : chaque couleur révèle quelque chose."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Les voyants",
                            content: "Voyant moteur = problème émission/combustion. Voyant huile = niveau/pression insuffisant. Voyant température = surchauffe. Voyant batterie = alternateur défaillant. Chaque voyant a une signification précise.",
                            illustration: "exclamationmark.triangle.fill",
                            example: "Comme les feux tricolores : chaque couleur vous dit quelque chose de différent."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Les vibrations",
                            content: "Vibration au ralenti = bougie défectueuse, support moteur. Vibration en roulant = roue déséquilibrée, cardan. Vibration au freinage = disque voilé. Localiser la vibration aide à identifier l'origine.",
                            illustration: "waveform.path.badge.plus",
                            example: "Comme sentir une vibration dans votre téléphone : vous savez d'où elle vient."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_3",
                    title: "Codes défauts OBD",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Qu'est-ce que l'OBD ?",
                            content: "OBD (On-Board Diagnostics) = système de diagnostic embarqué. Le calculateur moteur surveille en permanence tous les systèmes. Si un paramètre est anormal, il enregistre un code défaut et allume le voyant moteur.",
                            illustration: "cpu.fill",
                            example: "Comme un ordinateur qui surveille sa santé : s'il détecte un problème, il enregistre un code d'erreur."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Types de codes",
                            content: "P0xxx = problème générique (ex: P0301 = raté d'allumage cylindre 1). P1xxx = spécifique constructeur. B = carrosserie, C = châssis, U = réseau. Les codes P sont les plus fréquents pour le moteur.",
                            illustration: "number.circle.fill",
                            example: "Comme un code postal : les lettres indiquent la catégorie, les chiffres le détail précis."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "La valise diagnostic",
                            content: "Outil professionnel qui se branche sur la prise OBD (sous le volant). Lit les codes, efface les défauts, affiche les valeurs en temps réel. Indispensable pour un diagnostic moderne. Certaines applications smartphone peuvent aussi lire les codes basiques.",
                            illustration: "ipad",
                            example: "Comme un scanner médical : il regarde à l'intérieur pour voir ce qui ne va pas."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_4",
                    title: "Analyse logique cause → effet",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .process,
                            title: "L'arbre de diagnostic",
                            content: "Partez d'un symptôme. Listez toutes les causes possibles. Pour chaque cause, testez : si A alors B. Si B n'est pas présent, A n'est pas la cause. Continuez jusqu'à isoler la cause réelle. Documentez chaque test.",
                            illustration: "tree.fill",
                            example: "Comme un arbre de décision : chaque branche est une possibilité, vous suivez celle qui correspond aux faits."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Éviter les pièges",
                            content: "Ne sautez pas aux conclusions. Un code P0301 (raté cylindre 1) peut être causé par : bougie, bobine, injecteur, compression, ou même une fuite d'air. Testez méthodiquement. Un symptôme peut avoir plusieurs causes, une cause peut avoir plusieurs symptômes.",
                            illustration: "exclamationmark.triangle",
                            example: "Comme un puzzle : chaque pièce doit s'emboîter. Si une pièce ne correspond pas, cherchez-en une autre."
                        )
                    ]
                )
            ],
            quiz: CourseContent.CourseQuiz(
                questions: [
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q1",
                        question: "Quelle est la première étape d'un diagnostic ?",
                        type: .multipleChoice,
                        answers: ["Changer des pièces au hasard", "Collecter les symptômes", "Réinitialiser l'ECU", "Vider le réservoir"],
                        correctAnswerIndex: 1,
                        explanation: "La collecte précise des symptômes est la base de tout diagnostic. Sans connaître les symptômes, impossible d'établir un diagnostic."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q2",
                        question: "Un code OBD P0301 signifie un raté d'allumage sur le cylindre 1.",
                        type: .trueFalse,
                        answers: ["Vrai", "Faux"],
                        correctAnswerIndex: 0,
                        explanation: "Exactement ! P0301 indique un raté d'allumage (misfire) sur le cylindre numéro 1. Cela peut avoir plusieurs causes possibles."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q3",
                        question: "Que signifie une fumée bleue à l'échappement ?",
                        type: .multipleChoice,
                        answers: ["Eau dans la combustion", "Huile brûlée", "Excès de carburant", "Normal, rien d'anormal"],
                        correctAnswerIndex: 1,
                        explanation: "La fumée bleue indique que de l'huile brûle dans la chambre de combustion, souvent due à des segments de piston usés."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q4",
                        question: "Il faut toujours traiter la cause racine, pas seulement le symptôme.",
                        type: .trueFalse,
                        answers: ["Vrai", "Faux"],
                        correctAnswerIndex: 0,
                        explanation: "Oui ! Traiter uniquement le symptôme fait que le problème reviendra. Il faut identifier et corriger la cause profonde."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q5",
                        question: "Quel outil permet de lire les codes défauts OBD ?",
                        type: .multipleChoice,
                        answers: ["Multimètre", "Valise diagnostic", "Pompe à vide", "Manomètre"],
                        correctAnswerIndex: 1,
                        explanation: "La valise diagnostic (ou scanner OBD) est l'outil professionnel pour lire et interpréter les codes défauts enregistrés par le calculateur."
                    )
                ]
            ),
            summary: CourseContent.CourseSummary(
                keyPoints: [
                    "Le diagnostic suit une méthodologie systématique et logique",
                    "Les symptômes (bruit, fumée, voyants) sont des indices précieux",
                    "Les codes OBD guident mais ne remplacent pas l'analyse",
                    "Toujours chercher la cause racine, pas seulement le symptôme"
                ],
                nextCourseId: "car_electrical",
                motivationalMessage: "Félicitations ! Vous maîtrisez maintenant les techniques de diagnostic professionnel. Vous pouvez analyser les problèmes comme un expert. Le dernier cours vous initiera à l'électricité automobile."
            ),
            videos: [
                CourseContent.CourseVideo(
                    id: "video_1",
                    title: "Méthodologie de diagnostic automobile",
                    youtubeId: "QOYg2zct8xE",
                    description: "Comment établir un diagnostic structuré et professionnel",
                    duration: "15:30"
                ),
                CourseContent.CourseVideo(
                    id: "video_2",
                    title: "Lire les codes défauts OBD",
                    youtubeId: "8VlGHjUJ1lE",
                    description: "Tutoriel complet sur l'utilisation d'une valise diagnostic",
                    duration: "18:45"
                ),
                CourseContent.CourseVideo(
                    id: "video_3",
                    title: "Cas réels de diagnostic moteur",
                    youtubeId: "2VZQ4lVhXg4",
                    description: "Études de cas concrets de diagnostics complexes",
                    duration: "22:10"
                )
            ]
        )
    }
    
    // MARK: - Car Electrical Course
    private func getCarElectricalContent() -> CourseContent {
        CourseContent(
            courseId: "car_electrical",
            introduction: CourseContent.CourseIntroduction(
                objectives: [
                    "Comprendre les bases de l'électricité automobile",
                    "Identifier les composants électriques principaux",
                    "Lire et interpréter des schémas électriques simplifiés",
                    "Diagnostiquer des pannes électriques courantes"
                ],
                learningOutcomes: [
                    "Vous saurez expliquer tension, courant et résistance",
                    "Vous comprendrez le rôle de la batterie, alternateur et démarreur",
                    "Vous pourrez identifier un court-circuit ou une panne de composant",
                    "Vous saurez lire un schéma électrique de base"
                ],
                context: "L'électricité automobile est partout : éclairage, démarrage, injection, confort. Sans électricité, votre voiture ne démarre même pas. Comprendre les bases de l'électricité vous permettra de diagnostiquer de nombreux problèmes et de comprendre comment fonctionne votre véhicule moderne, qui est avant tout électronique."
            ),
            modules: [
                CourseContent.CourseModule(
                    id: "module_1",
                    title: "Bases de l'électricité",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .concept,
                            title: "Tension (Volts)",
                            content: "La tension, mesurée en Volts (V), est la 'pression' électrique. Une batterie de 12V crée une pression de 12 volts. Plus la tension est élevée, plus l'énergie peut être transmise. Standard automobile : 12V (24V pour poids lourds).",
                            illustration: "bolt.fill",
                            example: "Comme la pression de l'eau dans un tuyau : plus la pression est élevée, plus l'eau peut parcourir de distance ou actionner des machines."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .concept,
                            title: "Courant (Ampères)",
                            content: "Le courant, mesuré en Ampères (A), est le 'débit' d'électricité. Plus un composant consomme, plus il nécessite de courant. Un démarreur consomme 100-200A, une ampoule consomme 2-5A.",
                            illustration: "arrow.right.circle.fill",
                            example: "Comme le débit d'eau dans un tuyau : plus le robinet est ouvert, plus le débit est important."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .concept,
                            title: "Résistance (Ohms)",
                            content: "La résistance, mesurée en Ohms (Ω), s'oppose au passage du courant. Un fil a une faible résistance (laisse passer), une ampoule a une résistance (transforme en lumière). Loi d'Ohm : U = R × I (Tension = Résistance × Courant).",
                            illustration: "waveform.path",
                            example: "Comme un rétrécissement dans un tuyau : il limite le débit. Plus la résistance est grande, moins le courant passe."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_2",
                    title: "La batterie",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Rôle de la batterie",
                            content: "La batterie stocke l'énergie électrique chimiquement. Elle fournit l'énergie pour démarrer (démarreur = 100-200A) et alimente les systèmes quand le moteur est arrêté. Standard : 12V, 50-100Ah (Ampères-heures = capacité).",
                            illustration: "battery.100",
                            example: "Comme une pile géante rechargeable : elle stocke l'énergie pour la restituer quand nécessaire."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Symptômes de panne",
                            content: "Batterie faible : démarrage lent, voyant batterie, phares qui faiblissent. Batterie morte : aucun démarrage, aucun voyant. Batterie qui se décharge : problème de charge (alternateur) ou consommation parasite. Test : tension < 12V moteur arrêté = batterie faible.",
                            illustration: "exclamationmark.triangle.fill",
                            example: "Comme une pile de lampe torche qui s'épuise : au début ça fonctionne mal, puis plus rien."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Durée de vie",
                            content: "Une batterie dure généralement 4-5 ans. Facteurs d'usure : températures extrêmes, décharges profondes, vibrations. Vérification : tension (12,6V chargée), test de charge, état visuel (pas de gonflement).",
                            illustration: "clock.fill",
                            example: "Comme une pile : elle a une durée de vie limitée et s'use avec le temps et l'usage."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_3",
                    title: "Alternateur et démarreur",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "L'alternateur",
                            content: "L'alternateur transforme l'énergie mécanique (rotation du moteur) en électricité. Il recharge la batterie et alimente tous les systèmes électriques quand le moteur tourne. Fonctionne grâce à une courroie. Génère 13,5-14,5V pour recharger la batterie (12V).",
                            illustration: "arrow.triangle.2.circlepath",
                            example: "Comme un générateur de vélo : quand vous pédalez, il produit de l'électricité pour alimenter la lumière."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Le démarreur",
                            content: "Le démarreur est un moteur électrique puissant qui fait tourner le moteur pour le démarrer. Consomme 100-200A pendant quelques secondes. S'engage sur le volant moteur, fait tourner, puis se désengage automatiquement.",
                            illustration: "arrow.clockwise.circle.fill",
                            example: "Comme démarrer une tondeuse à gazon : vous tirez sur la corde pour faire tourner le moteur. Le démarreur fait ça électriquement."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Signes de panne",
                            content: "Alternateur défaillant : voyant batterie, batterie qui se décharge, phares qui faiblissent au ralenti. Démarreur défaillant : clic mais pas de démarrage (solenoïde), grincement (pignon), rien (électrique).",
                            illustration: "exclamationmark.shield.fill",
                            example: "Si l'alternateur ne charge plus, c'est comme pédaler un vélo qui ne produit plus d'électricité : la batterie se vide."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_4",
                    title: "Fusibles et relais",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Les fusibles",
                            content: "Les fusibles protègent les circuits. Si le courant devient trop élevé (court-circuit, surcharge), le fusible fond et coupe le circuit, protégeant les composants. Chaque circuit a son fusible calibré (ex: 5A pour éclairage, 30A pour démarreur).",
                            illustration: "flame.fill",
                            example: "Comme un disjoncteur dans une maison : il saute si la consommation est trop élevée, protégeant votre installation."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .component,
                            title: "Les relais",
                            content: "Les relais sont des interrupteurs électriques commandés électriquement. Un petit courant commande un gros courant. Permettent de commander des composants puissants (démarreur, phares) avec un petit interrupteur. Ex: appuyer sur le bouton de démarrage active un relais qui alimente le démarreur.",
                            illustration: "power",
                            example: "Comme un interrupteur de lumière qui commande un gros projecteur : vous appuyez sur un petit bouton, mais ça contrôle une grosse consommation."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Diagnostic",
                            content: "Si un système ne fonctionne plus : 1) Vérifier le fusible (visuellement ou avec testeur). 2) Vérifier le relais (clic audible, test de continuité). 3) Vérifier le composant lui-même. Les fusibles grillés indiquent souvent un problème sous-jacent (court-circuit).",
                            illustration: "magnifyingglass",
                            example: "Comme vérifier l'ampoule d'une lampe qui ne s'allume plus : vous vérifiez d'abord la prise, puis l'ampoule."
                        )
                    ]
                ),
                CourseContent.CourseModule(
                    id: "module_5",
                    title: "Schémas électriques",
                    content: [
                        CourseContent.CourseModule.ModuleSection(
                            type: .concept,
                            title: "Lire un schéma",
                            content: "Un schéma électrique représente les composants par des symboles et les connexions par des lignes. Batterie = + et -. Interrupteur = ligne avec interruption. Ampoule = cercle avec X. Fusible = rectangle avec ligne au milieu. Suivez le chemin du courant : de la batterie (+) au composant, puis retour à la batterie (-).",
                            illustration: "doc.text.fill",
                            example: "Comme une carte routière : les lignes sont les routes, les symboles sont les villes (composants). Vous suivez le chemin du courant."
                        ),
                        CourseContent.CourseModule.ModuleSection(
                            type: .text,
                            title: "Circuit de base",
                            content: "Un circuit électrique a besoin de : source (batterie +), conducteur (fil), charge (ampoule, moteur), retour (fil -). Si une partie manque, le circuit est ouvert = pas de courant = rien ne fonctionne. Court-circuit = connexion directe + vers - = très dangereux.",
                            illustration: "arrow.triangle.2.circlepath",
                            example: "Comme un circuit d'eau : réservoir (batterie) → tuyau (fil) → turbine (composant) → retour au réservoir. Si le tuyau est coupé, l'eau ne circule pas."
                        )
                    ]
                )
            ],
            quiz: CourseContent.CourseQuiz(
                questions: [
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q1",
                        question: "Quelle est la tension standard d'une batterie automobile ?",
                        type: .multipleChoice,
                        answers: ["6V", "12V", "24V", "220V"],
                        correctAnswerIndex: 1,
                        explanation: "La tension standard d'une batterie automobile est de 12 Volts (24V pour les poids lourds)."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q2",
                        question: "L'alternateur recharge la batterie quand le moteur tourne.",
                        type: .trueFalse,
                        answers: ["Vrai", "Faux"],
                        correctAnswerIndex: 0,
                        explanation: "Exactement ! L'alternateur transforme l'énergie mécanique du moteur en électricité pour recharger la batterie et alimenter les systèmes."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q3",
                        question: "Que se passe-t-il si un fusible fond ?",
                        type: .multipleChoice,
                        answers: ["Le circuit fonctionne mieux", "Le circuit est coupé et protégé", "La tension augmente", "Rien, c'est normal"],
                        correctAnswerIndex: 1,
                        explanation: "Quand un fusible fond, il coupe le circuit, protégeant ainsi les composants d'une surcharge ou d'un court-circuit."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q4",
                        question: "Un court-circuit est une connexion directe entre le + et le - de la batterie.",
                        type: .trueFalse,
                        answers: ["Vrai", "Faux"],
                        correctAnswerIndex: 0,
                        explanation: "Oui, un court-circuit est une connexion directe qui crée un courant très élevé, dangereux et qui peut provoquer un incendie. C'est pourquoi les fusibles sont essentiels."
                    ),
                    CourseContent.CourseQuiz.QuizQuestion(
                        id: "q5",
                        question: "Quel composant consomme le plus de courant au démarrage ?",
                        type: .multipleChoice,
                        answers: ["Les phares", "Le démarreur", "L'autoradio", "Les essuie-glaces"],
                        correctAnswerIndex: 1,
                        explanation: "Le démarreur consomme 100-200 Ampères pendant quelques secondes au démarrage, c'est le composant le plus gourmand."
                    )
                ]
            ),
            summary: CourseContent.CourseSummary(
                keyPoints: [
                    "L'électricité automobile fonctionne en 12V (tension standard)",
                    "Batterie stocke, alternateur produit, démarreur consomme",
                    "Fusibles et relais protègent et contrôlent les circuits",
                    "Un schéma électrique suit le chemin du courant de + à -"
                ],
                nextCourseId: nil,
                motivationalMessage: "Parfait ! Vous maîtrisez maintenant les bases de l'électricité automobile. Votre véhicule moderne est avant tout électronique, et vous comprenez maintenant comment cela fonctionne. Continuez à apprendre et à pratiquer !"
            ),
            videos: [
                CourseContent.CourseVideo(
                    id: "video_1",
                    title: "Bases de l'électricité automobile",
                    youtubeId: "QOYg2zct8xE",
                    description: "Introduction complète aux concepts d'électricité pour l'automobile",
                    duration: "12:20"
                ),
                CourseContent.CourseVideo(
                    id: "video_2",
                    title: "Tester batterie et alternateur",
                    youtubeId: "8VlGHjUJ1lE",
                    description: "Comment diagnostiquer une panne de batterie ou d'alternateur",
                    duration: "10:45"
                ),
                CourseContent.CourseVideo(
                    id: "video_3",
                    title: "Lire un schéma électrique",
                    youtubeId: "2VZQ4lVhXg4",
                    description: "Tutoriel pour comprendre et lire les schémas électriques de voiture",
                    duration: "14:30"
                ),
                CourseContent.CourseVideo(
                    id: "video_4",
                    title: "Diagnostic de court-circuit",
                    youtubeId: "5-Mjf0m2oK4",
                    description: "Comment trouver et réparer un court-circuit dans un circuit automobile",
                    duration: "16:15"
                )
            ]
        )
    }
    
    private func getGenericCourseContent(for course: Course) -> CourseContent {
        CourseContent(
            courseId: course.id,
            introduction: CourseContent.CourseIntroduction(
                objectives: ["Objectif 1", "Objectif 2"],
                learningOutcomes: ["Compétence 1", "Compétence 2"],
                context: "Contenu en cours de préparation..."
            ),
            modules: [],
            quiz: CourseContent.CourseQuiz(questions: []),
            summary: CourseContent.CourseSummary(
                keyPoints: [],
                nextCourseId: nil,
                motivationalMessage: "Ce cours sera bientôt disponible !"
            ),
            videos: nil
        )
    }
    
    // MARK: - AI Assistant for Questions
    func askCourseQuestion(question: String, courseContext: String) async -> String {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else {
            return "Je ne peux pas répondre sans connexion à l'IA. Réessayez plus tard."
        }
        
        let prompt = """
        Tu es un assistant pédagogique en mécanique automobile.
        
        Contexte du cours: \(courseContext)
        
        Question de l'apprenant: \(question)
        
        Réponds de manière:
        - Pédagogique et claire
        - Adaptée à un débutant
        - Avec des exemples concrets si possible
        - En maximum 3-4 phrases
        
        Si la question n'est pas claire, demande des précisions.
        """
        
        return await callSimpleAPI(prompt: prompt) ?? "Désolé, je n'ai pas pu générer de réponse. Réessayez plus tard."
    }
    
    private func callSimpleAPI(prompt: String) async -> String? {
        guard let apiKey = getAPIKey(), !apiKey.isEmpty else { return nil }
        guard let url = URL(string: "https://api.deepseek.com/v1/chat/completions") else { return nil }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15.0
        
        let payload: [String: Any] = [
            "model": "deepseek-chat",
            "messages": [
                ["role": "system", "content": "Tu es un assistant pédagogique expert en mécanique, clair et concis."],
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.7,
            "max_tokens": 200
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, _) = try await URLSession.shared.data(for: request)
            
            struct Response: Codable {
                let choices: [Choice]
                struct Choice: Codable {
                    let message: Message
                }
                struct Message: Codable {
                    let content: String
                }
            }
            
            let decoded = try JSONDecoder().decode(Response.self, from: data)
            return decoded.choices.first?.message.content.trimmingCharacters(in: .whitespacesAndNewlines) ?? nil
        } catch {
            return nil
        }
    }
}

