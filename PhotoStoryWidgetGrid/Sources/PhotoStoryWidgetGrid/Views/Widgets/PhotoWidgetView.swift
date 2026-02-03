//
//  PhotoWidgetView.swift
//  PhotoStoryWidgetGrid
//
//  照片 Widget：從相簿選擇照片，比例 6×4
//

import SwiftUI
import PhotosUI

struct PhotoWidgetView: View {
    let widget: Widget
    var onUpdateContent: ((WidgetContent) -> Void)?
    var onLongPressForDrag: (() -> Void)? = nil

    @State private var selectedItem: PhotosPickerItem?
    @State private var loadedImageData: Data?

    private var displayImage: Data? {
        loadedImageData ?? widget.content?.photoImageData
    }

    var body: some View {
        PhotosPicker(
            selection: $selectedItem,
            matching: .images,
            photoLibrary: .shared()
        ) {
            Group {
                if let data = displayImage, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                        .clipped()
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 32))
                            .foregroundColor(.gray)
                        Text("點擊選擇照片")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
        .contentShape(Rectangle())
        .overlay(alignment: .topLeading) {
            if let onLongPressForDrag {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.5), radius: 1, x: 0, y: 1)
                    .frame(width: 44, height: 44)
                    .background(Color.black.opacity(0.25))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .contentShape(Rectangle())
                    .padding(8)
                    .onLongPressGesture(minimumDuration: 0.35) {
                        onLongPressForDrag()
                    }
            }
        }
        .onChange(of: selectedItem) { newItem in
            Task {
                guard let item = newItem else { return }
                if let data = try? await item.loadTransferable(type: Data.self), !data.isEmpty {
                    await MainActor.run {
                        loadedImageData = data
                        var newContent = widget.content ?? WidgetContent(photoImageData: nil)
                        newContent.photoImageData = data
                        onUpdateContent?(newContent)
                    }
                }
            }
        }
    }
}
