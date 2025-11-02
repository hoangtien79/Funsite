//
//  FacebookPostComposerView.swift
//  Funsite
//
//  Composer view for creating engaging Facebook posts with media
//

import SwiftUI

struct FacebookPostComposerView: View {
    @StateObject private var apiService = FacebookAPIService()
    @State private var postText = ""
    @State private var selectedImages: [UIImage] = []
    @State private var selectedVideoURL: URL?
    @State private var showMediaPicker = false
    @State private var isPosting = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var showAuthSheet = false

    // Authentication fields
    @State private var accessToken = ""
    @State private var pageAccessToken = ""
    @State private var pageId = ""

    // Engagement tips
    @State private var showEngagementTips = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Authentication Status
                    authenticationSection

                    // Post Composer
                    postComposerSection

                    // Media Preview
                    if !selectedImages.isEmpty {
                        mediaPreviewSection
                    }

                    if selectedVideoURL != nil {
                        videoPreviewSection
                    }

                    // Engagement Tips
                    engagementTipsSection

                    // Action Buttons
                    actionButtonsSection
                }
                .padding()
            }
            .navigationTitle("Post to Facebook")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showMediaPicker) {
                MediaPicker(
                    selectedImages: $selectedImages,
                    selectedVideoURL: $selectedVideoURL,
                    maxSelection: 10
                )
            }
            .sheet(isPresented: $showAuthSheet) {
                authenticationView
            }
            .alert("Post Status", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
            .overlay {
                if isPosting {
                    ZStack {
                        Color.black.opacity(0.4)
                            .ignoresSafeArea()

                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.5)
                            Text("Posting to Facebook...")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                        .padding(40)
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                    }
                }
            }
        }
    }

    // MARK: - View Components

    private var authenticationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: apiService.isAuthenticated ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(apiService.isAuthenticated ? .green : .red)

                Text(apiService.isAuthenticated ? "Connected to Facebook" : "Not Connected")
                    .font(.headline)

                Spacer()

                Button(action: { showAuthSheet = true }) {
                    Text(apiService.isAuthenticated ? "Change" : "Connect")
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }

            if apiService.isAuthenticated {
                Text("Page ID: \(apiService.pageId ?? "Personal Profile")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }

    private var postComposerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What's on your mind?")
                .font(.headline)

            TextEditor(text: $postText)
                .frame(minHeight: 120)
                .padding(8)
                .background(Color(.tertiarySystemBackground))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )

            Text("\(postText.count) characters")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var mediaPreviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Selected Images (\(selectedImages.count))")
                    .font(.headline)

                Spacer()

                Button(action: { selectedImages.removeAll() }) {
                    Text("Clear All")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }

            ImagePreviewView(images: selectedImages) { index in
                selectedImages.remove(at: index)
            }
        }
    }

    private var videoPreviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "video.fill")
                    .foregroundColor(.blue)

                Text("Video Selected")
                    .font(.headline)

                Spacer()

                Button(action: { selectedVideoURL = nil }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                }
            }
            .padding()
            .background(Color(.tertiarySystemBackground))
            .cornerRadius(8)

            Text("Note: Video posts work best with engaging captions!")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var engagementTipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: { showEngagementTips.toggle() }) {
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.yellow)

                    Text("Tips for Maximum Engagement")
                        .font(.headline)

                    Spacer()

                    Image(systemName: showEngagementTips ? "chevron.up" : "chevron.down")
                }
            }

            if showEngagementTips {
                VStack(alignment: .leading, spacing: 8) {
                    tipRow(icon: "photo.fill", text: "Use high-quality images (1080x1080 or 1200x630)")
                    tipRow(icon: "video.fill", text: "Videos under 2 minutes get 60% more engagement")
                    tipRow(icon: "text.quote", text: "Ask questions to encourage comments")
                    tipRow(icon: "clock.fill", text: "Post during peak hours (1-3 PM)")
                    tipRow(icon: "number", text: "Use 1-2 relevant hashtags maximum")
                    tipRow(icon: "face.smiling", text: "Include emojis to increase visual appeal")
                    tipRow(icon: "link", text: "Add call-to-action (CTA) for better engagement")
                }
                .padding(.top, 8)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }

    private func tipRow(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 20)

            Text(text)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var actionButtonsSection: some View {
        VStack(spacing: 12) {
            Button(action: { showMediaPicker = true }) {
                HStack {
                    Image(systemName: "photo.on.rectangle.angled")
                    Text("Add Photos/Video")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue.opacity(0.1))
                .foregroundColor(.blue)
                .cornerRadius(12)
            }
            .disabled(!apiService.isAuthenticated)

            Button(action: postToFacebook) {
                HStack {
                    Image(systemName: "paperplane.fill")
                    Text("Post to Facebook")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(canPost ? Color.blue : Color.gray)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(!canPost || isPosting)
        }
    }

    private var authenticationView: some View {
        NavigationView {
            Form {
                Section(header: Text("Facebook API Credentials")) {
                    TextField("Access Token", text: $accessToken)
                        .autocapitalization(.none)

                    TextField("Page Access Token (optional)", text: $pageAccessToken)
                        .autocapitalization(.none)

                    TextField("Page ID (optional)", text: $pageId)
                        .autocapitalization(.none)
                }

                Section(header: Text("How to Get Tokens")) {
                    Text("1. Go to developers.facebook.com")
                    Text("2. Create an app or use existing one")
                    Text("3. Get User Access Token from Graph API Explorer")
                    Text("4. For pages: Use Access Token Tool to get page token")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            .navigationTitle("Authentication")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        showAuthSheet = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        apiService.authenticate(
                            accessToken: accessToken,
                            pageAccessToken: pageAccessToken.isEmpty ? nil : pageAccessToken,
                            pageId: pageId.isEmpty ? nil : pageId
                        )
                        showAuthSheet = false
                    }
                    .disabled(accessToken.isEmpty)
                }
            }
        }
    }

    // MARK: - Computed Properties

    private var canPost: Bool {
        apiService.isAuthenticated && !postText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Actions

    private func postToFacebook() {
        isPosting = true

        if let videoURL = selectedVideoURL {
            // Post with video
            guard let videoData = try? Data(contentsOf: videoURL) else {
                alertMessage = "Failed to load video data"
                showAlert = true
                isPosting = false
                return
            }

            apiService.postWithVideo(message: postText, videoData: videoData) { result in
                handlePostResult(result)
            }
        } else if !selectedImages.isEmpty {
            // Post with images
            apiService.postWithImages(message: postText, images: selectedImages) { result in
                handlePostResult(result)
            }
        } else {
            // Text only post
            apiService.postMixedContent(message: postText, images: []) { result in
                handlePostResult(result)
            }
        }
    }

    private func handlePostResult(_ result: Result<String, Error>) {
        DispatchQueue.main.async {
            isPosting = false

            switch result {
            case .success(let postId):
                alertMessage = "Successfully posted to Facebook!\nPost ID: \(postId)"
                showAlert = true

                // Clear the form
                postText = ""
                selectedImages.removeAll()
                selectedVideoURL = nil

            case .failure(let error):
                alertMessage = "Failed to post: \(error.localizedDescription)"
                showAlert = true
            }
        }
    }
}

#Preview {
    FacebookPostComposerView()
}
