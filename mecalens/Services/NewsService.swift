//
//  NewService.swift
//  mecaLens1
//
//  Created by mac01L04 on 24/11/2025.
//

import Foundation

struct NewsArticle: Identifiable {
    let id = UUID()
    let title: String
    let description: String?
    let url: String
    let urlToImage: String?
    let sourceName: String?
    let publishedAt: Date?
}

@MainActor
final class NewsService: NSObject, ObservableObject {
    @Published var articles: [NewsArticle] = []
    
    private var currentElement = ""
    private var currentTitle = ""
    private var currentDescription = ""
    private var currentLink = ""
    private var currentDate = ""
    private var currentImageURL: String?
    private var currentSource: String?
    private var limit = 6
    
    func fetchVehicleNews(pageSize: Int = 6) async {
        limit = pageSize
        
        // Ajouter un timestamp et un paramètre aléatoire pour forcer le refresh
        let timestamp = Int(Date().timeIntervalSince1970)
        let random = Int.random(in: 1000...9999)
        guard let url = URL(string: "https://news.google.com/rss/search?q=vehicule+automobile+transport&hl=fr&gl=FR&ceid=FR:fr&tbs=qdr:d&_=\(timestamp)\(random)") else {
            return
        }
        
        do {
            var request = URLRequest(url: url)
            request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
            request.timeoutInterval = 15
            request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")
            request.setValue("no-cache", forHTTPHeaderField: "Pragma")
            
            // Vider les articles avant de charger de nouveaux
            await MainActor.run {
                articles.removeAll()
            }
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // Vérifier que la réponse est valide
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                await MainActor.run {
                    parseGoogleFeed(data: data)
                }
            } else {
                print("NewsService: Invalid response")
            }
        } catch {
            print("NewsService error:", error)
        }
    }
    
    private func parseGoogleFeed(data: Data) {
        // Vider d'abord pour forcer la mise à jour de la vue
        articles.removeAll()
        currentElement = ""
        currentTitle = ""
        currentDescription = ""
        currentLink = ""
        currentDate = ""
        currentImageURL = nil
        currentSource = nil
        
        let parser = XMLParser(data: data)
        parser.delegate = self
        parser.shouldResolveExternalEntities = false
        parser.parse()
        
        // Forcer la mise à jour de la vue après le parsing
        objectWillChange.send()
    }
}

extension NewsService: XMLParserDelegate {
    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
        currentElement = elementName
        
        if elementName == "item" {
            currentTitle = ""
            currentDescription = ""
            currentLink = ""
            currentDate = ""
            currentImageURL = nil
            currentSource = nil
        }
        
        // Extraire les images depuis media:content ou enclosure
        if elementName.lowercased() == "media:content" || elementName.lowercased() == "enclosure",
           let url = attributeDict["url"] {
            // Vérifier que c'est bien une image
            let lowercasedURL = url.lowercased()
            if lowercasedURL.contains(".jpg") || 
               lowercasedURL.contains(".jpeg") || 
               lowercasedURL.contains(".png") || 
               lowercasedURL.contains(".webp") ||
               lowercasedURL.contains(".gif") ||
               lowercasedURL.contains("googleusercontent") ||
               attributeDict["type"]?.lowercased().contains("image") == true {
                currentImageURL = url
            }
        }
        
        // Extraire aussi depuis les attributs media:thumbnail
        if elementName.lowercased() == "media:thumbnail",
           let url = attributeDict["url"] {
            currentImageURL = url
        }
        
        // Extraire depuis content:encoded si présent
        if elementName.lowercased() == "content:encoded" {
            // Le contenu sera dans foundCharacters
        }
        
        if elementName.lowercased().contains("source") {
            currentSource = ""
        }
    }
    
    func parser(_ parser: XMLParser, foundCharacters string: String) {
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        switch currentElement {
        case "title":
            currentTitle += trimmed + " "
        case "description":
            currentDescription += trimmed + " "
        case "link":
            currentLink += trimmed
        case "pubDate":
            currentDate += trimmed
        case let name where name.lowercased().contains("source"):
            currentSource? += trimmed
        case "content:encoded":
            // Ajouter aussi au description pour extraction d'images
            currentDescription += trimmed + " "
        default:
            break
        }
    }
    
    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        if elementName == "item" {
            guard !currentTitle.isEmpty, !currentLink.isEmpty else { return }
            
            let cleanDescription = sanitize(description: currentDescription)
            
            // Essayer plusieurs méthodes pour extraire l'image
            var imageURL = currentImageURL
            
            // Si pas d'image depuis media:content, essayer depuis la description HTML
            if imageURL == nil || imageURL?.isEmpty == true {
                imageURL = extractFirstImageURL(from: currentDescription)
            }
            
            // Si toujours pas d'image, essayer depuis le lien de l'article
            if imageURL == nil || imageURL?.isEmpty == true {
                imageURL = extractImageFromLink(currentLink)
            }
            
            // Dernier recours : essayer de construire une URL d'image Google News
            if imageURL == nil || imageURL?.isEmpty == true {
                // Google News utilise parfois des URLs d'images dans un format spécifique
                // On peut essayer d'extraire depuis le lien de l'article
                if currentLink.contains("news.google.com") {
                    // Essayer de trouver une image dans le lien lui-même
                    if let imageInLink = extractImageFromGoogleNewsLink(currentLink) {
                        imageURL = imageInLink
                    }
                }
            }
            
            // Debug: afficher si on a trouvé une image
            if let img = imageURL {
                print("NewsService: Image trouvée pour '\(currentTitle.prefix(50))': \(img)")
            } else {
                print("NewsService: Aucune image trouvée pour '\(currentTitle.prefix(50))'")
            }
            
            let article = NewsArticle(
                title: currentTitle.trimmingCharacters(in: .whitespacesAndNewlines),
                description: cleanDescription,
                url: currentLink.trimmingCharacters(in: .whitespacesAndNewlines),
                urlToImage: imageURL?.trimmingCharacters(in: .whitespacesAndNewlines),
                sourceName: currentSource?.trimmingCharacters(in: .whitespacesAndNewlines),
                publishedAt: parseDate(currentDate)
            )
            articles.append(article)
            
            if articles.count >= limit {
                parser.abortParsing()
            }
        }
    }
    
    private func extractImageFromLink(_ link: String) -> String? {
        // Pour Google News, on peut parfois extraire l'image depuis l'URL
        // Format typique: https://news.google.com/rss/articles/...
        // On peut essayer de construire une URL d'image alternative
        return nil // Laisser vide pour l'instant, peut être amélioré avec une API
    }
    
    private func extractImageFromGoogleNewsLink(_ link: String) -> String? {
        // Google News utilise parfois des URLs d'images dans le format:
        // https://lh3.googleusercontent.com/...
        // On peut essayer de chercher ce pattern dans le lien
        if let range = link.range(of: "googleusercontent.com") {
            // Extraire la partie de l'URL qui pourrait contenir l'image
            let substring = link[..<range.upperBound]
            // Chercher une URL complète d'image
            if let imageRange = link.range(of: "https://", options: .backwards) {
                let potentialImageURL = String(link[imageRange.lowerBound...])
                if potentialImageURL.contains("googleusercontent") {
                    return potentialImageURL
                }
            }
        }
        return nil
    }
    
    private func sanitize(description: String) -> String? {
        guard !description.isEmpty else { return nil }
        let data = Data(description.utf8)
        guard let attributed = try? NSAttributedString(
            data: data,
            options: [
                .documentType: NSAttributedString.DocumentType.html,
                .characterEncoding: String.Encoding.utf8.rawValue
            ],
            documentAttributes: nil
        ) else {
            return description
        }
        let trimmed = attributed.string.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
    
    private func extractFirstImageURL(from html: String) -> String? {
        guard !html.isEmpty else { return nil }
        
        // Chercher différentes variantes d'URLs d'images dans le HTML
        let patterns = [
            // Pattern 1: src="url"
            "src=[\"']([^\"']+\\.(jpg|jpeg|png|webp|gif|bmp)[^\"']*)[\"']",
            // Pattern 2: url="url"
            "url=[\"']([^\"']+\\.(jpg|jpeg|png|webp|gif|bmp)[^\"']*)[\"']",
            // Pattern 3: data-src (lazy loading)
            "data-src=[\"']([^\"']+\\.(jpg|jpeg|png|webp|gif|bmp)[^\"']*)[\"']",
            // Pattern 4: data-lazy-src
            "data-lazy-src=[\"']([^\"']+\\.(jpg|jpeg|png|webp|gif|bmp)[^\"']*)[\"']",
            // Pattern 5: Chercher dans les balises img
            "<img[^>]+src=[\"']([^\"']+)[\"']",
            // Pattern 6: Chercher Google News image proxy
            "https://[^\"'\\s]+googleusercontent\\.com/[^\"'\\s]+",
            // Pattern 7: Chercher n'importe quelle URL d'image
            "https?://[^\"'\\s]+\\.(jpg|jpeg|png|webp|gif|bmp)(\\?[^\"'\\s]*)?"
        ]
        
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]),
               let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)) {
                
                // Essayer d'extraire le premier groupe de capture
                for i in 1..<match.numberOfRanges {
                    if match.range(at: i).location != NSNotFound,
                       let range = Range(match.range(at: i), in: html) {
                        var url = String(html[range])
                        
                        // Nettoyer l'URL
                        url = url.replacingOccurrences(of: "&amp;", with: "&")
                        url = url.replacingOccurrences(of: "&lt;", with: "<")
                        url = url.replacingOccurrences(of: "&gt;", with: ">")
                        
                        // Vérifier que c'est une URL valide
                        if url.hasPrefix("http://") || url.hasPrefix("https://") {
                            // Vérifier que c'est bien une image
                            let lowercased = url.lowercased()
                            if lowercased.contains(".jpg") || 
                               lowercased.contains(".jpeg") || 
                               lowercased.contains(".png") || 
                               lowercased.contains(".webp") ||
                               lowercased.contains(".gif") ||
                               lowercased.contains("googleusercontent") ||
                               lowercased.contains("image") {
                                return url
                            }
                        }
                    }
                }
            }
        }
        
        // Fallback : chercher manuellement "src=" ou "url="
        let searchStrings = ["src=\"", "src='", "url=\"", "url='", "data-src=\""]
        for searchString in searchStrings {
            if let range = html.range(of: searchString, options: .caseInsensitive) {
        let substring = html[range.upperBound...]
                let quoteChar = searchString.last == "\"" ? "\"" : "'"
                if let endRange = substring.firstIndex(of: Character(quoteChar)) {
                    var url = String(substring[..<endRange])
                    url = url.replacingOccurrences(of: "&amp;", with: "&")
                    
                    if url.hasPrefix("http://") || url.hasPrefix("https://") {
                        return url
                    }
                }
            }
        }
        
        return nil
    }
    
    private func parseDate(_ value: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "E, d MMM yyyy HH:mm:ss Z"
        return formatter.date(from: value)
    }
}

