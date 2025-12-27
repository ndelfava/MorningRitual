//
//  PhotoFetcher.swift
//  MorningRitual
//
//  Created by Nathan  Del Fava on 2025/12/24.
//

import Foundation
import SwiftUI // For Image

class PhotoFetcher: ObservableObject {
    @Published var backgroundImage: Image? // Will hold our fetched image
    @Published var currentPhotoURL: URL? // Stores the URL for the current photo
    
    private let apiKey = "GmlOmn1FQxI1rnu4Tbomo2Oph21emEqINKZIO4iwMgdNz8IG03QH3yGe"

    func fetchRandomPhoto(query: String = "nature") async {
        // Generate a random page number to ensure a different image every time
        let randomPage = Int.random(in: 1...1000)
        
        // Add &page=\(randomPage) to the URL
        guard let url = URL(string: "https://api.pexels.com/v1/search?query=\(query)&per_page=1&page=\(randomPage)&orientation=landscape") else { return }

        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "Authorization")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // Check for success
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                let decodedResponse = try JSONDecoder().decode(PexelsResponse.self, from: data)
                
                if let photo = decodedResponse.photos.first {
                    await fetchImage(from: photo.src.large2x)
                }
            }
        } catch {
            print("Pexels fetch failed: \(error.localizedDescription)")
        }
    }
    
    private func fetchImage(from urlString: String) async {
        guard let url = URL(string: urlString) else { return }
        
        do {
            // 1. Fetch the raw data (Data is Sendable, so this is safe)
            let (data, _) = try await URLSession.shared.data(from: url)
            
            // 2. Move to the MainActor BEFORE creating the NSImage
            await MainActor.run {
                if let nsImage = NSImage(data: data) {
                    // Now this is safe because we are already on the MainActor
                    self.backgroundImage = Image(nsImage: nsImage)
                }
            }
        } catch {
            print("Error loading image from URL: \(error.localizedDescription)")
        }
    }
}

// MARK: - Pexels JSON Models

struct PexelsResponse: Codable {
    let photos: [PexelsPhoto]
}

struct PexelsPhoto: Codable {
    let src: PexelsPhotoSrc
    let photographer: String
}

struct PexelsPhotoSrc: Codable {
    let original, large2x, large, medium: String
    let small, portrait, landscape, tiny: String
}
