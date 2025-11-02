//
//  FacebookManager.swift
//  Funsite
//
//  Facebook API Manager for posting images and videos
//

import Foundation
import SwiftUI

@MainActor
class FacebookManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var accessToken: String?
    @Published var pageId: String?
    @Published var isPosting = false
    @Published var lastError: String?
    
    private let appId = "YOUR_FACEBOOK_APP_ID"
    private let appSecret = "YOUR_FACEBOOK_APP_SECRET"
    
    // MARK: - Authentication
    
    func authenticate(token: String, pageId: String) {
        self.accessToken = token
        self.pageId = pageId
        self.isAuthenticated = true
    }
    
    // MARK: - Post with Media
    
    func postToFacebook(caption: String, mediaItems: [MediaItem]) async throws -> String {
        guard let token = accessToken, let pageId = pageId else {
            throw FacebookError.notAuthenticated
        }
        
        isPosting = true
        defer { isPosting = false }
        
        do {
            if mediaItems.isEmpty {
                // Text-only post
                return try await postTextOnly(caption: caption, token: token, pageId: pageId)
            } else if mediaItems.count == 1 {
                // Single media post
                let item = mediaItems[0]
                if item.isVideo {
                    return try await postVideo(caption: caption, videoData: item.data, token: token, pageId: pageId)
                } else {
                    return try await postSinglePhoto(caption: caption, imageData: item.data, token: token, pageId: pageId)
                }
            } else {
                // Multiple photos
                return try await postMultiplePhotos(caption: caption, mediaItems: mediaItems, token: token, pageId: pageId)
            }
        } catch {
            lastError = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Private Posting Methods
    
    private func postTextOnly(caption: String, token: String, pageId: String) async throws -> String {
        let endpoint = "https://graph.facebook.com/v18.0/\(pageId)/feed"
        
        var components = URLComponents(string: endpoint)!
        components.queryItems = [
            URLQueryItem(name: "message", value: caption),
            URLQueryItem(name: "access_token", value: token)
        ]
        
        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw FacebookError.postFailed
        }
        
        let result = try JSONDecoder().decode(PostResponse.self, from: data)
        return result.id
    }
    
    private func postSinglePhoto(caption: String, imageData: Data, token: String, pageId: String) async throws -> String {
        let endpoint = "https://graph.facebook.com/v18.0/\(pageId)/photos"
        
        let boundary = UUID().uuidString
        var request = URLRequest(url: URL(string: endpoint)!)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Add caption
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"message\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(caption)\r\n".data(using: .utf8)!)
        
        // Add image
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"source\"; filename=\"photo.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)
        
        // Add access token
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"access_token\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(token)\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw FacebookError.postFailed
        }
        
        let result = try JSONDecoder().decode(PostResponse.self, from: data)
        return result.id
    }
    
    private func postMultiplePhotos(caption: String, mediaItems: [MediaItem], token: String, pageId: String) async throws -> String {
        // Step 1: Upload all photos and get their IDs
        var photoIds: [String] = []
        
        for item in mediaItems where !item.isVideo {
            let photoId = try await uploadPhoto(imageData: item.data, token: token, pageId: pageId)
            photoIds.append(photoId)
        }
        
        // Step 2: Create the post with all photo IDs
        let endpoint = "https://graph.facebook.com/v18.0/\(pageId)/feed"
        
        var components = URLComponents(string: endpoint)!
        var queryItems = [
            URLQueryItem(name: "message", value: caption),
            URLQueryItem(name: "access_token", value: token)
        ]
        
        for (index, photoId) in photoIds.enumerated() {
            queryItems.append(URLQueryItem(name: "attached_media[\(index)]", value: "{\"media_fbid\":\"\(photoId)\"}"))
        }
        
        components.queryItems = queryItems
        
        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw FacebookError.postFailed
        }
        
        let result = try JSONDecoder().decode(PostResponse.self, from: data)
        return result.id
    }
    
    private func uploadPhoto(imageData: Data, token: String, pageId: String) async throws -> String {
        let endpoint = "https://graph.facebook.com/v18.0/\(pageId)/photos"
        
        let boundary = UUID().uuidString
        var request = URLRequest(url: URL(string: endpoint)!)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Add published=false to upload without posting
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"published\"\r\n\r\n".data(using: .utf8)!)
        body.append("false\r\n".data(using: .utf8)!)
        
        // Add image
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"source\"; filename=\"photo.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)
        
        // Add access token
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"access_token\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(token)\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw FacebookError.uploadFailed
        }
        
        let result = try JSONDecoder().decode(PhotoUploadResponse.self, from: data)
        return result.id
    }
    
    private func postVideo(caption: String, videoData: Data, token: String, pageId: String) async throws -> String {
        let endpoint = "https://graph.facebook.com/v18.0/\(pageId)/videos"
        
        let boundary = UUID().uuidString
        var request = URLRequest(url: URL(string: endpoint)!)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Add description
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"description\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(caption)\r\n".data(using: .utf8)!)
        
        // Add video
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"source\"; filename=\"video.mp4\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: video/mp4\r\n\r\n".data(using: .utf8)!)
        body.append(videoData)
        body.append("\r\n".data(using: .utf8)!)
        
        // Add access token
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"access_token\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(token)\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw FacebookError.postFailed
        }
        
        let result = try JSONDecoder().decode(PostResponse.self, from: data)
        return result.id
    }
}

// MARK: - Models

struct MediaItem: Identifiable {
    let id = UUID()
    let data: Data
    let isVideo: Bool
    let thumbnail: UIImage?
}

struct PostResponse: Codable {
    let id: String
}

struct PhotoUploadResponse: Codable {
    let id: String
}

enum FacebookError: LocalizedError {
    case notAuthenticated
    case postFailed
    case uploadFailed
    case invalidMedia
    
    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "Please authenticate with Facebook first"
        case .postFailed:
            return "Failed to post to Facebook"
        case .uploadFailed:
            return "Failed to upload media"
        case .invalidMedia:
            return "Invalid media format"
        }
    }
}
