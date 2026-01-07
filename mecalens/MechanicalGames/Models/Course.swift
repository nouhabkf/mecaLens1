//
//  Course.swift
//  mecaLens1
//
//  Modèle pour les cours mécaniques
//

import Foundation

struct Course: Identifiable, Codable {
    let id: String
    let title: String
    let duration: Int // en minutes
    let level: CourseLevel
    let description: String
    let icon: String
    let category: CourseCategory
    
    enum CourseLevel: String, Codable, CaseIterable {
        case beginner = "Débutant"
        case intermediate = "Intermédiaire"
        case advanced = "Avancé"
        
        var color: String {
            switch self {
            case .beginner: return "green"
            case .intermediate: return "orange"
            case .advanced: return "red"
            }
        }
    }
    
    enum CourseCategory: String, Codable {
        case engine = "Moteur"
        case braking = "Freinage"
        case fuel = "Carburant"
        case electrical = "Électricité"
        case transmission = "Transmission"
        case diagnostics = "Diagnostic"
    }
}

struct CourseContent: Codable {
    var courseId: String
    let introduction: CourseIntroduction
    let modules: [CourseModule]
    let quiz: CourseQuiz
    let summary: CourseSummary
    let videos: [CourseVideo]?
    
    struct CourseVideo: Codable, Identifiable {
        let id: String
        let title: String
        let youtubeId: String
        let description: String
        let duration: String?
    }
    
    struct CourseIntroduction: Codable {
        let objectives: [String]
        let learningOutcomes: [String]
        let context: String
    }
    
    struct CourseModule: Codable, Identifiable {
        let id: String
        let title: String
        let content: [ModuleSection]
        
        struct ModuleSection: Codable {
            let type: SectionType
            let title: String?
            let content: String
            let illustration: String? // Nom de l'icône ou image
            let example: String?
            
            enum SectionType: String, Codable {
                case text = "text"
                case component = "component"
                case process = "process"
                case concept = "concept"
            }
        }
    }
    
    struct CourseQuiz: Codable {
        let questions: [QuizQuestion]
        
        struct QuizQuestion: Codable, Identifiable {
            let id: String
            let question: String
            let type: QuestionType
            let answers: [String]
            let correctAnswerIndex: Int
            let explanation: String
            
            enum QuestionType: String, Codable {
                case multipleChoice = "multipleChoice"
                case trueFalse = "trueFalse"
            }
        }
    }
    
    struct CourseSummary: Codable {
        let keyPoints: [String]
        let nextCourseId: String?
        let motivationalMessage: String
    }
}

// MARK: - Course Data
struct CourseData {
    static let courses: [Course] = [
        Course(
            id: "engine_basics",
            title: "Les bases du moteur",
            duration: 45,
            level: .beginner,
            description: "Découvrez les fondamentaux du fonctionnement d'un moteur thermique",
            icon: "engine.fill",
            category: .engine
        ),
        Course(
            id: "braking_system",
            title: "Système de freinage",
            duration: 30,
            level: .beginner,
            description: "Comprendre le fonctionnement des freins et leur maintenance",
            icon: "circle.hexagongrid.fill",
            category: .braking
        ),
        Course(
            id: "fuel_injection",
            title: "Injection et carburant",
            duration: 40,
            level: .intermediate,
            description: "Maîtrisez les systèmes d'injection moderne et la gestion du carburant",
            icon: "fuelpump.fill",
            category: .fuel
        ),
        Course(
            id: "advanced_diagnostics",
            title: "Diagnostic moteur avancé",
            duration: 60,
            level: .advanced,
            description: "Techniques avancées de diagnostic et résolution de pannes complexes",
            icon: "stethoscope",
            category: .diagnostics
        ),
        Course(
            id: "car_electrical",
            title: "Électricité automobile",
            duration: 50,
            level: .intermediate,
            description: "Comprendre les circuits électriques et les systèmes électroniques",
            icon: "bolt.fill",
            category: .electrical
        )
    ]
}

