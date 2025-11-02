//
//  MediaPicker.swift
//  Funsite
//
//  SwiftUI wrapper for PHPickerViewController to select photos and videos
//

import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

struct MediaPicker: UIViewControllerRepresentable {
    @Binding var selectedMedia: [MediaItem]
    @Environment(\.dismiss) var dismiss
    var allowsMultipleSelection: Bool = true
    var filter: PHPickerFilter = .any(of: [.images, .videos])
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var configuration = PHPickerConfiguration()
        configuration.selectionLimit = allowsMultipleSelection ? 10 : 1
        configuration.filter = filter
        
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: MediaPicker
        
        init(_ parent: MediaPicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            
            guard !results.isEmpty else { return }
            
            var mediaItems: [MediaItem] = []
            let group = DispatchGroup()
            
            for result in results {
                group.enter()
                
                let itemProvider = result.itemProvider
                
                // Check if it's a video
                if itemProvider.hasItemConformingToTypeIdentifier(UTType.movie.identifier) {
                    itemProvider.loadFileRepresentation(forTypeIdentifier: UTType.movie.identifier) { url, error in
                        defer { group.leave() }
                        
                        guard let url = url, error == nil else { return }
                        
                        do {
                            let data = try Data(contentsOf: url)
                            let thumbnail = self.generateVideoThumbnail(url: url)
                            
                            DispatchQueue.main.async {
                                let item = MediaItem(data: data, isVideo: true, thumbnail: thumbnail)
                                mediaItems.append(item)
                            }
                        } catch {
                            print("Error loading video: \(error)")
                        }
                    }
                }
                // Check if it's an image
                else if itemProvider.canLoadObject(ofClass: UIImage.self) {
                    itemProvider.loadObject(ofClass: UIImage.self) { image, error in
                        defer { group.leave() }
                        
                        guard let image = image as? UIImage, error == nil else { return }
                        
                        if let data = image.jpegData(compressionQuality: 0.8) {
                            DispatchQueue.main.async {
                                let item = MediaItem(data: data, isVideo: false, thumbnail: image)
                                mediaItems.append(item)
                            }
                        }
                    }
                } else {
                    group.leave()
                }
            }
            
            group.notify(queue: .main) {
                self.parent.selectedMedia = mediaItems
            }
        }
        
        private func generateVideoThumbnail(url: URL) -> UIImage? {
            let asset = AVAsset(url: url)
            let imageGenerator = AVAssetImageGenerator(asset: asset)
            imageGenerator.appliesPreferredTrackTransform = true
            
            let time = CMTime(seconds: 1, preferredTimescale: 60)
            
            do {
                let cgImage = try imageGenerator.copyCGImage(at: time, actualTime: nil)
                return UIImage(cgImage: cgImage)
            } catch {
                print("Error generating thumbnail: \(error)")
                return nil
            }
        }
    }
}

// MARK: - Media Preview View

struct MediaPreviewView: View {
    let mediaItem: MediaItem
    let onRemove: () -> Void
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            if let thumbnail = mediaItem.thumbnail {
                Image(uiImage: thumbnail)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 100, height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.blue, lineWidth: 2)
                    )
                
                if mediaItem.isVideo {
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.white)
                        .shadow(radius: 3)
                }
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 100, height: 100)
                    .overlay(
                        Image(systemName: mediaItem.isVideo ? "video.fill" : "photo.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.gray)
                    )
            }
            
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.red)
                    .background(Circle().fill(Color.white))
            }
            .offset(x: 8, y: -8)
        }
    }
}

// MARK: - Import AVFoundation for video thumbnail

import AVFoundation
