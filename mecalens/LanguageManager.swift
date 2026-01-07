//
//  LanguageManager.swift
//  mecaLens1
//
//  Language Management for the app
//

import SwiftUI

class LanguageManager: ObservableObject {
    @AppStorage("selectedLanguage") var selectedLanguage: String = "Français" {
        didSet {
            // Déclencher une mise à jour quand la langue change
            DispatchQueue.main.async {
                self.objectWillChange.send()
                // Notification pour forcer le refresh de toutes les vues
                NotificationCenter.default.post(name: NSNotification.Name("LanguageChanged"), object: nil)
            }
        }
    }
    
    static let shared = LanguageManager()
    
    private init() {}
    
    var currentLanguage: AppLanguage {
        switch selectedLanguage {
        case "English":
            return .english
        case "العربية":
            return .arabic
        default:
            return .french
        }
    }
    
    func setLanguage(_ language: AppLanguage) {
        switch language {
        case .french:
            selectedLanguage = "Français"
        case .english:
            selectedLanguage = "English"
        case .arabic:
            selectedLanguage = "العربية"
        }
        // Forcer la mise à jour de toutes les vues
        DispatchQueue.main.async {
            self.objectWillChange.send()
            // Notification pour forcer le refresh de toutes les vues
            NotificationCenter.default.post(name: NSNotification.Name("LanguageChanged"), object: nil)
        }
    }
    
    // Propriété pour la direction du texte (RTL pour arabe)
    var layoutDirection: LayoutDirection {
        switch currentLanguage {
        case .arabic:
            return .rightToLeft
        default:
            return .leftToRight
        }
    }
    
    // MARK: - Localized Strings
    func localized(_ key: String) -> String {
        switch currentLanguage {
        case .french:
            return frenchStrings[key] ?? key
        case .english:
            return englishStrings[key] ?? key
        case .arabic:
            return arabicStrings[key] ?? key
        }
    }
    
    private let frenchStrings: [String: String] = [
        "settings": "Paramètres",
        "profile": "Profil",
        "favorites": "Favoris",
        "history": "Historique",
        "statistics": "Statistiques",
        "help": "Aide",
        "about": "À propos",
        "language": "Langue",
        "dark_mode": "Mode sombre",
        "logout": "Déconnexion",
        "change_photo": "Changer la photo",
        "full_name": "Nom complet",
        "email": "Email",
        "no_items": "Aucun élément",
        "no_favorites": "Aucun favori",
        "no_history": "Aucun historique",
        "save": "Enregistrer",
        "cancel": "Annuler",
        "select_language": "Sélectionner la langue",
        "bibliotheque": "Bibliothèque",
        "rechercher_piece": "Rechercher une pièce...",
        "aucune_donnee": "Aucune donnée disponible",
        "reessayer": "Réessayer",
        "aucune_categorie": "Aucune catégorie disponible",
        "pieces_chargees": "pièces chargées",
        "aucune_piece": "Aucune pièce trouvée",
        "chargement": "Chargement de la bibliothèque...",
        "pieces": "pièces",
        "fermer": "Fermer",
        "no_recent_parts": "Aucune pièce récemment étudiée",
        "visit_library_hint": "Visitez la bibliothèque et cliquez sur une pièce pour commencer",
        "fiche_technique": "Fiche Technique",
        "home": "Accueil",
        "scanner": "Scanner",
        "quiz": "Quiz",
        "bibliotheque_tab": "Bibliothèque",
        "chatbot": "Chatbot",
        "dashboard": "Tableau de bord",
        "reglages": "Réglages",
        "assistant_vocal": "Assistant vocal",
        "mecaLens_bot": "MecaLens Bot",
        "email_label": "Email",
        "password": "Mot de passe",
        "password_label": "Mot de passe",
        "enter_email": "Entrez votre email",
        "enter_password": "Entrez votre mot de passe",
        "forgot_password": "Mot de passe oublié?",
        "login": "Se connecter",
        "logging_in": "Connexion...",
        "no_account": "Pas de compte?",
        "sign_up": "S'inscrire",
        "welcome": "Bienvenue",
        "user": "Utilisateur",
        "login_success": "Connexion réussie!",
        "login_error": "Email ou mot de passe incorrect",
        "enter_email_error": "Veuillez entrer votre email",
        "enter_password_error": "Veuillez entrer votre mot de passe",
        "recent_parts": "Pièces récemment étudiées",
        "search_results": "Résultats de recherche",
        "see_all": "Voir tout",
        "no_results": "Aucun résultat trouvé pour",
        "recommended": "Recommandé pour toi",
        "quizz": "Quizz",
        "maps": "Maps",
        "notifications": "Notifications",
        "sos": "SOS",
        "sos_numbers": "Numéros d'urgence",
        "mechanics_nearby": "Mécaniciens Proches",
        "find_mechanic": "Trouver un mécanicien",
        "stations_nearby": "Stations Proches",
        "stations_subtitle": "Agil, Ola, Total, etc.",
        "emergency_numbers": "Numéros d'Urgence",
        "call_quickly": "Appelez rapidement en cas d'urgence",
        "mechanics": "Mécaniciens",
        "choose_option": "Choisissez une option",
        "call_mechanic": "Appeler un Mécanicien",
        "see_numbers": "Voir la liste des numéros",
        "go_to_mechanic": "Aller vers Mécanicien Proche",
        "see_on_map": "Voir sur la carte",
        "available_mechanics": "Mécaniciens Disponibles",
        "call_directly": "Appelez directement",
        "location_permission": "Autorisation de Localisation",
        "location_message": "Veuillez autoriser l'accès à la localisation dans les paramètres pour voir les mécaniciens proches.",
        "location_message_stations": "Veuillez autoriser l'accès à la localisation dans les paramètres pour voir les stations proches.",
        "settings_button": "Paramètres",
        "breakdown_services": "Services de Dépannage",
        "find_help": "Trouvez rapidement l'aide dont vous avez besoin",
        "add_content": "Ajouter du Contenu",
        "add_content_hint": "Ajoutez une nouvelle pièce à la bibliothèque",
        "add_content_description": "Partagez vos connaissances en ajoutant de nouvelles pièces avec leurs détails",
        "sort_by": "Trier par",
        "sort_nom": "Nom",
        "sort_catégorie": "Catégorie",
        "sort_plus_récent": "Plus récent",
        "sort_plus_ancien": "Plus ancien",
        "part_name": "Nom de la pièce",
        "enter_part_name": "Entrez le nom de la pièce",
        "enter_category": "Entrez la catégorie",
        "add_image": "Ajouter une image",
        "submit": "Soumettre",
        "success": "Succès",
        "content_added_success": "Le contenu a été ajouté avec succès!",
        "ok": "OK",
        "description": "Description",
        "good_morning": "Bonjour",
        "good_afternoon": "Bon après-midi",
        "good_evening": "Bonsoir"
    ]
    
    private let englishStrings: [String: String] = [
        "settings": "Settings",
        "profile": "Profile",
        "favorites": "Favorites",
        "history": "History",
        "statistics": "Statistics",
        "help": "Help",
        "about": "About",
        "language": "Language",
        "dark_mode": "Dark Mode",
        "logout": "Logout",
        "change_photo": "Change Photo",
        "full_name": "Full Name",
        "email": "Email",
        "no_items": "No items",
        "no_favorites": "No favorites",
        "no_history": "No history",
        "save": "Save",
        "cancel": "Cancel",
        "select_language": "Select Language",
        "bibliotheque": "Library",
        "rechercher_piece": "Search for a part...",
        "aucune_donnee": "No data available",
        "reessayer": "Retry",
        "aucune_categorie": "No category available",
        "pieces_chargees": "parts loaded",
        "aucune_piece": "No part found",
        "chargement": "Loading library...",
        "pieces": "parts",
        "fermer": "Close",
        "no_recent_parts": "No recently studied parts",
        "visit_library_hint": "Visit the library and click on a part to get started",
        "fiche_technique": "Technical Sheet",
        "home": "Home",
        "scanner": "Scanner",
        "quiz": "Quiz",
        "bibliotheque_tab": "Library",
        "chatbot": "Chatbot",
        "dashboard": "Dashboard",
        "reglages": "Settings",
        "assistant_vocal": "Voice Assistant",
        "mecaLens_bot": "MecaLens Bot",
        "email_label": "Email",
        "password": "Password",
        "password_label": "Password",
        "enter_email": "Enter your email",
        "enter_password": "Enter your password",
        "forgot_password": "Forgot password?",
        "login": "Login",
        "logging_in": "Logging in...",
        "no_account": "No account?",
        "sign_up": "Sign up",
        "welcome": "Welcome",
        "user": "User",
        "login_success": "Login successful!",
        "login_error": "Email or password incorrect",
        "enter_email_error": "Please enter your email",
        "enter_password_error": "Please enter your password",
        "recent_parts": "Recently studied parts",
        "search_results": "Search results",
        "see_all": "See all",
        "no_results": "No results found for",
        "recommended": "Recommended for you",
        "quizz": "Quiz",
        "maps": "Maps",
        "notifications": "Notifications",
        "sos": "SOS",
        "sos_numbers": "Emergency Numbers",
        "mechanics_nearby": "Nearby Mechanics",
        "find_mechanic": "Find a mechanic",
        "stations_nearby": "Nearby Stations",
        "stations_subtitle": "Agil, Ola, Total, etc.",
        "emergency_numbers": "Emergency Numbers",
        "call_quickly": "Call quickly in case of emergency",
        "mechanics": "Mechanics",
        "choose_option": "Choose an option",
        "call_mechanic": "Call a Mechanic",
        "see_numbers": "View numbers list",
        "go_to_mechanic": "Go to Nearby Mechanic",
        "see_on_map": "View on map",
        "available_mechanics": "Available Mechanics",
        "call_directly": "Call directly",
        "location_permission": "Location Permission",
        "location_message": "Please allow location access in settings to see nearby mechanics.",
        "location_message_stations": "Please allow location access in settings to see nearby stations.",
        "settings_button": "Settings",
        "breakdown_services": "Breakdown Services",
        "find_help": "Quickly find the help you need",
        "add_content": "Add Content",
        "add_content_hint": "Add a new part to the library",
        "add_content_description": "Share your knowledge by adding new parts with their details",
        "sort_by": "Sort by",
        "sort_nom": "Name",
        "sort_catégorie": "Category",
        "sort_plus_récent": "Most recent",
        "sort_plus_ancien": "Oldest",
        "part_name": "Part name",
        "enter_part_name": "Enter part name",
        "enter_category": "Enter category",
        "add_image": "Add image",
        "submit": "Submit",
        "success": "Success",
        "content_added_success": "Content added successfully!",
        "ok": "OK",
        "description": "Description",
        "good_morning": "Good morning",
        "good_afternoon": "Good afternoon",
        "good_evening": "Good evening"
    ]
    
    private let arabicStrings: [String: String] = [
        "settings": "الإعدادات",
        "profile": "الملف الشخصي",
        "favorites": "المفضلة",
        "history": "السجل",
        "statistics": "الإحصائيات",
        "help": "المساعدة",
        "about": "حول",
        "language": "اللغة",
        "dark_mode": "الوضع الداكن",
        "logout": "تسجيل الخروج",
        "change_photo": "تغيير الصورة",
        "full_name": "الاسم الكامل",
        "email": "البريد الإلكتروني",
        "no_items": "لا توجد عناصر",
        "no_favorites": "لا توجد مفضلات",
        "no_history": "لا يوجد سجل",
        "save": "حفظ",
        "cancel": "إلغاء",
        "select_language": "اختر اللغة",
        "bibliotheque": "المكتبة",
        "rechercher_piece": "البحث عن قطعة...",
        "aucune_donnee": "لا توجد بيانات متاحة",
        "reessayer": "إعادة المحاولة",
        "aucune_categorie": "لا توجد فئة متاحة",
        "pieces_chargees": "قطعة محملة",
        "aucune_piece": "لم يتم العثور على قطعة",
        "chargement": "جاري تحميل المكتبة...",
        "pieces": "قطع",
        "fermer": "إغلاق",
        "no_recent_parts": "لا توجد قطع تم دراستها مؤخراً",
        "visit_library_hint": "قم بزيارة المكتبة وانقر على قطعة للبدء",
        "fiche_technique": "الورقة التقنية",
        "home": "الرئيسية",
        "scanner": "الماسح",
        "quiz": "الاختبار",
        "bibliotheque_tab": "المكتبة",
        "chatbot": "المساعد",
        "dashboard": "لوحة التحكم",
        "reglages": "الإعدادات",
        "assistant_vocal": "المساعد الصوتي",
        "mecaLens_bot": "MecaLens Bot",
        "email_label": "البريد الإلكتروني",
        "password": "كلمة المرور",
        "password_label": "كلمة المرور",
        "enter_email": "أدخل بريدك الإلكتروني",
        "enter_password": "أدخل كلمة المرور",
        "forgot_password": "نسيت كلمة المرور?",
        "login": "تسجيل الدخول",
        "logging_in": "جاري تسجيل الدخول...",
        "no_account": "ليس لديك حساب?",
        "sign_up": "إنشاء حساب",
        "welcome": "مرحباً",
        "user": "المستخدم",
        "login_success": "تم تسجيل الدخول بنجاح!",
        "login_error": "البريد الإلكتروني أو كلمة المرور غير صحيحة",
        "enter_email_error": "يرجى إدخال بريدك الإلكتروني",
        "enter_password_error": "يرجى إدخال كلمة المرور",
        "recent_parts": "القطع المدروسة مؤخراً",
        "search_results": "نتائج البحث",
        "see_all": "عرض الكل",
        "no_results": "لم يتم العثور على نتائج لـ",
        "recommended": "موصى به لك",
        "quizz": "الاختبار",
        "maps": "الخرائط",
        "notifications": "الإشعارات",
        "sos": "الطوارئ",
        "sos_numbers": "أرقام الطوارئ",
        "mechanics_nearby": "الميكانيكيون القريبون",
        "find_mechanic": "العثور على ميكانيكي",
        "stations_nearby": "المحطات القريبة",
        "stations_subtitle": "أجيل، أولاً، توتال، إلخ",
        "emergency_numbers": "أرقام الطوارئ",
        "call_quickly": "اتصل بسرعة في حالة الطوارئ",
        "mechanics": "الميكانيكيون",
        "choose_option": "اختر خياراً",
        "call_mechanic": "اتصل بميكانيكي",
        "see_numbers": "عرض قائمة الأرقام",
        "go_to_mechanic": "الذهاب إلى ميكانيكي قريب",
        "see_on_map": "عرض على الخريطة",
        "available_mechanics": "الميكانيكيون المتاحون",
        "call_directly": "اتصل مباشرة",
        "location_permission": "إذن الموقع",
        "location_message": "يرجى السماح بالوصول إلى الموقع في الإعدادات لرؤية الميكانيكيين القريبين.",
        "location_message_stations": "يرجى السماح بالوصول إلى الموقع في الإعدادات لرؤية المحطات القريبة.",
        "settings_button": "الإعدادات",
        "breakdown_services": "خدمات الإصلاح",
        "find_help": "ابحث بسرعة عن المساعدة التي تحتاجها",
        "add_content": "إضافة محتوى",
        "add_content_hint": "أضف قطعة جديدة إلى المكتبة",
        "add_content_description": "شارك معرفتك بإضافة قطع جديدة مع تفاصيلها",
        "sort_by": "ترتيب حسب",
        "sort_nom": "الاسم",
        "sort_catégorie": "الفئة",
        "sort_plus_récent": "الأحدث",
        "sort_plus_ancien": "الأقدم",
        "part_name": "اسم القطعة",
        "enter_part_name": "أدخل اسم القطعة",
        "enter_category": "أدخل الفئة",
        "add_image": "إضافة صورة",
        "submit": "إرسال",
        "success": "نجح",
        "content_added_success": "تمت إضافة المحتوى بنجاح!",
        "ok": "حسناً",
        "description": "الوصف",
        "good_morning": "صباح الخير",
        "good_afternoon": "مساء الخير",
        "good_evening": "مساء الخير"
    ]
}

enum AppLanguage: String, CaseIterable {
    case french = "Français"
    case english = "English"
    case arabic = "العربية"
    
    var flag: String {
        switch self {
        case .french: return "🇫🇷"
        case .english: return "🇬🇧"
        case .arabic: return "🇸🇦"
        }
    }
}

