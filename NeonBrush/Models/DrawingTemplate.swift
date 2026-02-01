//
//  DrawingTemplate.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import UIKit

// 1. Định nghĩa 1 cái mẫu vẽ
struct DrawingTemplate {
    let id: String
    let imageName: String // Tên ảnh trong Assets
    let title: String
    let isPro: Bool // Sau này dùng để gắn icon Vương miện (Premium)
}

// 2. Định nghĩa các chủ đề
enum TemplateCategory: Int, CaseIterable {
    case all = 0
    case christmas
    case halloween
    case cartoon
    
    var title: String {
        switch self {
        case .all: return "Tất cả"
        case .christmas: return "Giáng sinh"
        case .halloween: return "Halloween"
        case .cartoon: return "Hoạt hình"
        }
    }
}
