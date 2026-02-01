//
//  HomeViewModel.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import Foundation

// Định nghĩa các hướng đi từ màn hình Home
enum HomeNavigation {
    case freeDraw
    case templateDraw
    case stepByStep // Đi học vẽ
    case gallery    // Đi xem kho ảnh
    
}

class HomeViewModel {
    // Biến closure để báo tin cho Controller biết phải đi đâu
    var onNavigate: ((HomeNavigation) -> Void)?
    
    // Logic khi bấm nút
    func didTapFreestyle() {
        // Sau này có thể thêm logic check quyền, check premium ở đây
        onNavigate?(.freeDraw)
    }
    func didTapTemplate() {
        onNavigate?(.templateDraw)
    }
    
    func didTapStepByStep() {
        onNavigate?(.stepByStep)
    }
    
    func didTapGallery() {
        onNavigate?(.gallery)
    }
}
