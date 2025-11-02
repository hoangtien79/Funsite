//
//  ContentView.swift
//  Funsite
//
//  Created by Tien Hoang  on 10/24/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var facebookManager = FacebookManager()
    @State private var caption = ""
    @State private var selectedMedia: [MediaItem] = []
    @State private var showMediaPicker = false
    @State private var showAuthSheet = false
    @State private var showTipsSheet = false
    @State private var selectedCategory: PostCategory = .general
    @State private var showSuccessAlert = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    
    @State private var accessToken = ""
    @State private var pageId = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    headerSection
                    
                    // Authentication Status
                    authenticationSection
                    
                    if facebookManager.isAuthenticated {
                        // Category Selector
                        categorySection
                        
                        // Caption Input
                        captionSection
                        
                        // Media Selection
                        mediaSection
                        
                        // Engagement Tips
                        tipsSection
                        
                        // Post Button
                        postButton
                    }
                }
                .padding()
            }
            .navigationTitle("Facebook Poster")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showMediaPicker) {
                MediaPicker(selectedMedia: $selectedMedia)
            }
            .sheet(isPresented: $showAuthSheet) {
                authenticationView
            }
            .sheet(isPresented: $showTipsSheet) {
                tipsDetailView
            }
            .alert("Success!", isPresented: $showSuccessAlert) {
                Button("OK", role: .cancel) {
                    resetForm()
                }
            } message: {
                Text("Your post has been published to Facebook! 🎉")
            }
            .alert("Error", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "megaphone.fill")
                .font(.system(size: 50))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text("Create Engaging Posts")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Post images & videos to get more views")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.vertical)
    }
    
    // MARK: - Authentication Section
    
    private var authenticationSection: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: facebookManager.isAuthenticated ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(facebookManager.isAuthenticated ? .green : .red)
                
                Text(facebookManager.isAuthenticated ? "Connected to Facebook" : "Not Connected")
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button(facebookManager.isAuthenticated ? "Disconnect" : "Connect") {
                    if facebookManager.isAuthenticated {
                        facebookManager.isAuthenticated = false
                        facebookManager.accessToken = nil
                        facebookManager.pageId = nil
                    } else {
                        showAuthSheet = true
                    }
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Category Section
    
    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Post Category")
                .font(.headline)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(PostCategory.allCases, id: \.self) { category in
                        CategoryButton(
                            category: category,
                            isSelected: selectedCategory == category
                        ) {
                            selectedCategory = category
                            updateCaptionWithCategory()
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Caption Section
    
    private var captionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Caption")
                    .font(.headline)
                
                Spacer()
                
                Text("\(caption.count) characters")
                    .font(.caption)
                    .foregroundColor(caption.count > 80 && caption.count < 200 ? .green : .orange)
                
                Button(action: {
                    caption = EngagementTips.generateOptimizedCaption(
                        topic: "your topic",
                        includeHashtags: true,
                        category: selectedCategory.rawValue.lowercased()
                    )
                }) {
                    Image(systemName: "wand.and.stars")
                        .foregroundColor(.purple)
                }
            }
            
            TextEditor(text: $caption)
                .frame(minHeight: 120)
                .padding(8)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                )
            
            // Caption validation
            if !caption.isEmpty {
                let validation = EngagementTips.validateCaption(caption)
                if !validation.isOptimal {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(validation.suggestions, id: \.self) { suggestion in
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "lightbulb.fill")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                                Text(suggestion)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(12)
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(8)
                }
            }
        }
    }
    
    // MARK: - Media Section
    
    private var mediaSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Media")
                    .font(.headline)
                
                Spacer()
                
                Button(action: { showMediaPicker = true }) {
                    Label("Add Media", systemImage: "photo.on.rectangle.angled")
                        .font(.subheadline)
                }
                .buttonStyle(.borderedProminent)
            }
            
            if !selectedMedia.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(selectedMedia) { item in
                            MediaPreviewView(mediaItem: item) {
                                selectedMedia.removeAll { $0.id == item.id }
                            }
                        }
                    }
                }
                
                HStack {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(.blue)
                    Text("\(selectedMedia.count) media item(s) selected")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "photo.stack")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    Text("No media selected")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("Tap 'Add Media' to select photos or videos")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(40)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Tips Section
    
    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                Text("Quick Tip")
                    .font(.headline)
                
                Spacer()
                
                Button("More Tips") {
                    showTipsSheet = true
                }
                .font(.caption)
                .buttonStyle(.bordered)
            }
            
            Text(EngagementTips.getRandomTip())
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.yellow.opacity(0.1))
                .cornerRadius(12)
        }
    }
    
    // MARK: - Post Button
    
    private var postButton: some View {
        Button(action: postToFacebook) {
            HStack {
                if facebookManager.isPosting {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Image(systemName: "paperplane.fill")
                    Text("Post to Facebook")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                LinearGradient(
                    colors: [.blue, .purple],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(caption.isEmpty || facebookManager.isPosting)
        .opacity(caption.isEmpty || facebookManager.isPosting ? 0.6 : 1.0)
    }
    
    // MARK: - Authentication View
    
    private var authenticationView: some View {
        NavigationView {
            Form {
                Section {
                    Text("To post to Facebook, you need:")
                        .font(.subheadline)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Facebook Page Access Token", systemImage: "key.fill")
                        Label("Facebook Page ID", systemImage: "number")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                } header: {
                    Text("Requirements")
                }
                
                Section {
                    TextField("Access Token", text: $accessToken)
                        .textContentType(.password)
                    
                    TextField("Page ID", text: $pageId)
                        .keyboardType(.numberPad)
                } header: {
                    Text("Credentials")
                } footer: {
                    Text("Get these from Facebook Developer Console")
                }
                
                Section {
                    Button("Connect") {
                        facebookManager.authenticate(token: accessToken, pageId: pageId)
                        showAuthSheet = false
                    }
                    .disabled(accessToken.isEmpty || pageId.isEmpty)
                    
                    Button("Cancel", role: .cancel) {
                        showAuthSheet = false
                    }
                }
            }
            .navigationTitle("Facebook Authentication")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    // MARK: - Tips Detail View
    
    private var tipsDetailView: some View {
        NavigationView {
            List {
                Section("Best Posting Times") {
                    ForEach(EngagementTips.bestPostingTimes, id: \.self) { tip in
                        Text(tip)
                    }
                }
                
                Section("Content Tips") {
                    ForEach(EngagementTips.contentTips, id: \.self) { tip in
                        Text(tip)
                    }
                }
                
                Section("Video Tips") {
                    ForEach(EngagementTips.videoTips, id: \.self) { tip in
                        Text(tip)
                    }
                }
                
                Section("Image Tips") {
                    ForEach(EngagementTips.imageTips, id: \.self) { tip in
                        Text(tip)
                    }
                }
                
                Section("Engagement Boosters") {
                    ForEach(EngagementTips.engagementBoosters, id: \.self) { tip in
                        Text(tip)
                    }
                }
                
                Section("Hashtag Strategy") {
                    ForEach(EngagementTips.hashtagTips, id: \.self) { tip in
                        Text(tip)
                    }
                }
            }
            .navigationTitle("Engagement Tips")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showTipsSheet = false
                    }
                }
            }
        }
    }
    
    // MARK: - Helper Functions
    
    private func updateCaptionWithCategory() {
        if caption.isEmpty {
            caption = EngagementTips.generateOptimizedCaption(
                topic: "your topic",
                includeHashtags: true,
                category: selectedCategory.rawValue.lowercased()
            )
        }
    }
    
    private func postToFacebook() {
        Task {
            do {
                _ = try await facebookManager.postToFacebook(
                    caption: caption,
                    mediaItems: selectedMedia
                )
                showSuccessAlert = true
            } catch {
                errorMessage = error.localizedDescription
                showErrorAlert = true
            }
        }
    }
    
    private func resetForm() {
        caption = ""
        selectedMedia = []
        selectedCategory = .general
    }
}

// MARK: - Category Button

struct CategoryButton: View {
    let category: PostCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: category.icon)
                    .font(.title2)
                Text(category.rawValue)
                    .font(.caption)
            }
            .frame(width: 80, height: 80)
            .background(isSelected ? Color.blue : Color.gray.opacity(0.2))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(12)
        }
    }
}

#Preview {
    ContentView()
}
