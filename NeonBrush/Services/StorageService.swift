//
//  StorageService.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 28/1/26.
//

import UIKit


protocol StorageServiceProtocol {
    func saveImageToDocuments(image: UIImage, name: String) -> Result<URL, Error>
    func saveImageToPhotoLibrary(image: UIImage)
    func fetchGalleryItems() -> [GalleryItem]
    func deleteImage(at url: URL) -> Result<Void, Error>
}

class StorageService: StorageServiceProtocol {
    
    // Tên folder riêng để tránh lẫn lộn file rác
    private let galleryFolderName = "NeonBrush_Gallery"
    
    // --- HELPER: Lấy đường dẫn folder riêng ---
    private func getGalleryFolderURL() -> URL? {
        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        return documentsDirectory.appendingPathComponent(galleryFolderName)
    }
    
    // --- LOGIC 1: TẠO FOLDER NẾU CHƯA CÓ ---
    private func createGalleryFolderIfNeeded() {
        guard let folderURL = getGalleryFolderURL() else { return }
        if !FileManager.default.fileExists(atPath: folderURL.path) {
            try? FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true, attributes: nil)
        }
    }
    
    // --- LOGIC 2: LƯU ẢNH ---
    func saveImageToDocuments(image: UIImage, name: String) -> Result<URL, Error> {
        createGalleryFolderIfNeeded()
        
        guard let folderURL = getGalleryFolderURL() else {
            return .failure(NSError(domain: "Storage", code: 0, userInfo: [NSLocalizedDescriptionKey: "Lỗi đường dẫn"]))
        }
        
        // Tạo tên file: NeonBrush_TenNguoiDungNhap.png
        let fileName = "NeonBrush_\(name).png"
        let fileURL = folderURL.appendingPathComponent(fileName)
        
        guard let data = image.pngData() else {
            return .failure(NSError(domain: "Storage", code: 1, userInfo: [NSLocalizedDescriptionKey: "Lỗi nén ảnh"]))
        }
        
        do {
            try data.write(to: fileURL)
            print("✅ Đã lưu vào: \(fileURL.path)")
            return .success(fileURL)
        } catch {
            return .failure(error)
        }
    }
    
    func saveImageToPhotoLibrary(image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
    }
    
    // --- LOGIC 3: LOAD ẢNH ---
    func fetchGalleryItems() -> [GalleryItem] {
        var items: [GalleryItem] = []
        guard let folderURL = getGalleryFolderURL() else { return [] }
        if !FileManager.default.fileExists(atPath: folderURL.path) {
            return []
        }
        do {
            let fileURLs = try FileManager.default.contentsOfDirectory(at: folderURL, includingPropertiesForKeys: [.creationDateKey], options: .skipsHiddenFiles)
            
            for fileURL in fileURLs {
                if fileURL.pathExtension == "png" && fileURL.lastPathComponent.hasPrefix("NeonBrush_") {
                    if let data = try? Data(contentsOf: fileURL), let image = UIImage(data: data) {
                        
                        // Lấy ngày tạo để sắp xếp
                        let attributes = try? FileManager.default.attributesOfItem(atPath: fileURL.path)
                        let date = attributes?[.creationDate] as? Date ?? Date()
                        
                        // Lấy tên hiển thị (Bỏ prefix NeonBrush_)
                        let rawName = fileURL.deletingPathExtension().lastPathComponent
                        let displayName = rawName.replacingOccurrences(of: "NeonBrush_", with: "")
                        
                        items.append(GalleryItem(name: displayName, image: image, url: fileURL, date: date))
                    }
                }
            }
        } catch {
            print("❌ Lỗi đọc gallery: \(error)")
        }
        // Sắp xếp mới nhất lên đầu
        return items.sorted(by: { $0.date > $1.date })
    }
    
    func deleteImage(at url: URL) -> Result<Void, Error> {
        do {
            try FileManager.default.removeItem(at: url)
            print("🗑️ Đã xoá file: \(url.lastPathComponent)")
            return .success(())
        } catch {
            print("❌ Lỗi xoá file: \(error)")
            return .failure(error)
        }
    }
}
