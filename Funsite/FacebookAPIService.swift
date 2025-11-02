//
//  FacebookAPIService.swift
//  Funsite
//
//  Facebook API Service for posting images and videos
//

import Foundation
import UIKit

class FacebookAPIService: ObservableObject {
    @Published var isAuthenticated = false
    @Published var accessToken: String?
    @Published var pageAccessToken: String?
    @Published var pageId: String?

    private let apiVersion = "v18.0"
    private let baseURL = "https://graph.facebook.com"

    // MARK: - Authentication

    /// Set the access token and page information
    func authenticate(accessToken: String, pageAccessToken: String? = nil, pageId: String? = nil) {
        self.accessToken = accessToken
        self.pageAccessToken = pageAccessToken
        self.pageId = pageId
        self.isAuthenticated = true
    }

    // MARK: - Posting with Media

    /// Post to Facebook with multiple images (creates carousel/album post)
    func postWithImages(
        message: String,
        images: [UIImage],
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        guard let token = pageAccessToken ?? accessToken else {
            completion(.failure(NSError(domain: "FacebookAPI", code: 401, userInfo: [NSLocalizedDescriptionKey: "Not authenticated"])))
            return
        }

        // Step 1: Upload all images first
        uploadImages(images, token: token) { [weak self] result in
            switch result {
            case .success(let photoIds):
                // Step 2: Create post with uploaded photos
                self?.createPhotoPost(message: message, photoIds: photoIds, token: token, completion: completion)
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    /// Post to Facebook with a video
    func postWithVideo(
        message: String,
        videoData: Data,
        thumbnailImage: UIImage? = nil,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        guard let token = pageAccessToken ?? accessToken else {
            completion(.failure(NSError(domain: "FacebookAPI", code: 401, userInfo: [NSLocalizedDescriptionKey: "Not authenticated"])))
            return
        }

        uploadVideo(videoData: videoData, message: message, token: token, completion: completion)
    }

    /// Post mixed content: text, images, and video link
    func postMixedContent(
        message: String,
        images: [UIImage],
        videoURL: String? = nil,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        guard let token = pageAccessToken ?? accessToken else {
            completion(.failure(NSError(domain: "FacebookAPI", code: 401, userInfo: [NSLocalizedDescriptionKey: "Not authenticated"])))
            return
        }

        if !images.isEmpty {
            postWithImages(message: message, images: images, completion: completion)
        } else {
            // Post text only or with video link
            createTextPost(message: message, link: videoURL, token: token, completion: completion)
        }
    }

    // MARK: - Upload Helpers

    private func uploadImages(_ images: [UIImage], token: String, completion: @escaping (Result<[String], Error>) -> Void) {
        let group = DispatchGroup()
        var photoIds: [String] = []
        var uploadError: Error?

        for image in images {
            guard let imageData = image.jpegData(compressionQuality: 0.8) else { continue }

            group.enter()
            uploadPhoto(imageData: imageData, token: token) { result in
                switch result {
                case .success(let photoId):
                    photoIds.append(photoId)
                case .failure(let error):
                    uploadError = error
                }
                group.leave()
            }
        }

        group.notify(queue: .main) {
            if let error = uploadError {
                completion(.failure(error))
            } else {
                completion(.success(photoIds))
            }
        }
    }

    private func uploadPhoto(imageData: Data, token: String, completion: @escaping (Result<String, Error>) -> Void) {
        let target = pageId ?? "me"
        let endpoint = "\(baseURL)/\(apiVersion)/\(target)/photos"

        guard let url = URL(string: endpoint) else {
            completion(.failure(NSError(domain: "FacebookAPI", code: 400, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        // Add access token
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"access_token\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(token)\r\n".data(using: .utf8)!)

        // Add published=false to get photo ID without posting
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"published\"\r\n\r\n".data(using: .utf8)!)
        body.append("false\r\n".data(using: .utf8)!)

        // Add image data
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"source\"; filename=\"photo.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let photoId = json["id"] as? String else {
                completion(.failure(NSError(domain: "FacebookAPI", code: 500, userInfo: [NSLocalizedDescriptionKey: "Failed to parse photo ID"])))
                return
            }

            completion(.success(photoId))
        }.resume()
    }

    private func uploadVideo(videoData: Data, message: String, token: String, completion: @escaping (Result<String, Error>) -> Void) {
        let target = pageId ?? "me"
        let endpoint = "\(baseURL)/\(apiVersion)/\(target)/videos"

        guard let url = URL(string: endpoint) else {
            completion(.failure(NSError(domain: "FacebookAPI", code: 400, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 120 // Videos can take longer to upload

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        // Add access token
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"access_token\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(token)\r\n".data(using: .utf8)!)

        // Add description
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"description\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(message)\r\n".data(using: .utf8)!)

        // Add video data
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"source\"; filename=\"video.mp4\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: video/mp4\r\n\r\n".data(using: .utf8)!)
        body.append(videoData)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let videoId = json["id"] as? String else {
                completion(.failure(NSError(domain: "FacebookAPI", code: 500, userInfo: [NSLocalizedDescriptionKey: "Failed to upload video"])))
                return
            }

            completion(.success(videoId))
        }.resume()
    }

    // MARK: - Create Posts

    private func createPhotoPost(message: String, photoIds: [String], token: String, completion: @escaping (Result<String, Error>) -> Void) {
        let target = pageId ?? "me"
        let endpoint = "\(baseURL)/\(apiVersion)/\(target)/feed"

        guard let url = URL(string: endpoint) else {
            completion(.failure(NSError(domain: "FacebookAPI", code: 400, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])))
            return
        }

        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)!
        var queryItems = [
            URLQueryItem(name: "access_token", value: token),
            URLQueryItem(name: "message", value: message)
        ]

        // Add attached media
        for (index, photoId) in photoIds.enumerated() {
            queryItems.append(URLQueryItem(name: "attached_media[\(index)]", value: "{\"media_fbid\":\"\(photoId)\"}"))
        }

        components.queryItems = queryItems

        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let postId = json["id"] as? String else {
                completion(.failure(NSError(domain: "FacebookAPI", code: 500, userInfo: [NSLocalizedDescriptionKey: "Failed to create post"])))
                return
            }

            completion(.success(postId))
        }.resume()
    }

    private func createTextPost(message: String, link: String?, token: String, completion: @escaping (Result<String, Error>) -> Void) {
        let target = pageId ?? "me"
        let endpoint = "\(baseURL)/\(apiVersion)/\(target)/feed"

        guard let url = URL(string: endpoint) else {
            completion(.failure(NSError(domain: "FacebookAPI", code: 400, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])))
            return
        }

        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)!
        var queryItems = [
            URLQueryItem(name: "access_token", value: token),
            URLQueryItem(name: "message", value: message)
        ]

        if let link = link {
            queryItems.append(URLQueryItem(name: "link", value: link))
        }

        components.queryItems = queryItems

        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let postId = json["id"] as? String else {
                completion(.failure(NSError(domain: "FacebookAPI", code: 500, userInfo: [NSLocalizedDescriptionKey: "Failed to create post"])))
                return
            }

            completion(.success(postId))
        }.resume()
    }
}
