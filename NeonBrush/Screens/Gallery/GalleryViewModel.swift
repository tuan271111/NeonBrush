//
//  GalleryViewModel.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 28/1/26.
//

import UIKit

class GalleryViewModel {
    
    private let storageService: StorageServiceProtocol
    private(set) var items: [GalleryItem] = []
    
    // Callback báo View reload
    var onDataLoaded: (() -> Void)?
    
    init(storageService: StorageServiceProtocol = StorageService()) {
        self.storageService = storageService
    }
    
    func loadData() {
        self.items = storageService.fetchGalleryItems()
        onDataLoaded?()
    }
    
    // Helpers cho View
    var numberOfItems: Int { items.count }
    
    func item(at index: Int) -> GalleryItem? {
        guard index >= 0 && index < items.count else { return nil }
        return items[index]
    }
}
