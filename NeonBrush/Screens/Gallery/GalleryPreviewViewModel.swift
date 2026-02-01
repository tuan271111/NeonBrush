//
//  GalleryPreviewViewModel.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 28/1/26.
//

import UIKit

class GalleryPreviewViewModel {
    
    private let storageService: StorageServiceProtocol
    let item: GalleryItem // Dữ liệu ảnh đang xem
    
    // Callbacks
    var onDeleteSuccess: (() -> Void)?
    var onError: ((String) -> Void)?
    
    init(item: GalleryItem, storageService: StorageServiceProtocol = StorageService()) {
        self.item = item
        self.storageService = storageService
    }
    
    func deleteImage() {
        let result = storageService.deleteImage(at: item.url)
        switch result {
        case .success:
            onDeleteSuccess?()
        case .failure(let error):
            onError?(error.localizedDescription)
        }
    }
}
