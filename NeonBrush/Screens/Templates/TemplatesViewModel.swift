//
//  TemplatesViewModel.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import Foundation

class TemplatesViewModel {
    
    // Closure báo tin cho Controller
    var onSelectTemplate: ((String?) -> Void)?
    var onReloadData: (() -> Void)?
    
    // Mock Data
    private var allTemplates: [DrawingTemplate] = [
        DrawingTemplate(id: "1", imageName: "xmas_tree", title: "Cây thông", isPro: false),
        DrawingTemplate(id: "2", imageName: "santa", title: "Ông già Noel", isPro: true),
        DrawingTemplate(id: "3", imageName: "pumpkin", title: "Bí ngô", isPro: false),
        DrawingTemplate(id: "4", imageName: "ghost", title: "Con ma", isPro: false),
        DrawingTemplate(id: "5", imageName: "cat", title: "Con mèo", isPro: true),
        DrawingTemplate(id: "6", imageName: "dog", title: "Con chó", isPro: true)
        
        
    ]
    
    var displayTemplates: [DrawingTemplate] = []
    
    init() {
        filterData(categoryIndex: 0)
    }
    
    // Hàm lọc dữ liệu
    func filterData(categoryIndex: Int) {
        guard let category = TemplateCategory(rawValue: categoryIndex) else { return }
        
        if category == .all {
            displayTemplates = allTemplates
        } else if category == .christmas {
             displayTemplates = allTemplates.filter { $0.title.contains("Noel") || $0.title.contains("thông") }
        } else if category == .halloween {
            displayTemplates = allTemplates.filter { $0.title.contains("ma") || $0.title.contains("Bí") }
        } else {
            displayTemplates = []
        }
        
        onReloadData?()
    }
    
    // --- CÁC HÀM MÀ BẠN ĐANG BỊ BÁO LỖI THIẾU ĐÂY ---
    
    func numberOfItems() -> Int {
        return displayTemplates.count
    }
    
    func item(at index: Int) -> DrawingTemplate {
        return displayTemplates[index]
    }
    
    // Hàm xử lý khi chọn "Vẽ Mới" (Trang trắng)
    func didSelectBaseTemplate() {
        onSelectTemplate?(nil)
    }
    
    // Hàm xử lý khi chọn 1 ảnh mẫu
    func didSelectItem(at index: Int) {
        let template = displayTemplates[index]
        onSelectTemplate?(template.imageName)
    }
}
