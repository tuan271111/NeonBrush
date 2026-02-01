//
//  ChooseCanvasViewModel.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 30/1/26.
//

import Foundation
import CoreGraphics // Để dùng CGFloat

class ChooseCanvasViewModel {
    
    // MARK: - Data Source
    // Logic ánh xạ: Index 0 -> 1:1, Index 1 -> 4:5, Index 2 -> 9:16
    private let ratios: [CGFloat] = [1.0, 0.8, 0.5625]
    
    // MARK: - Properties
    private(set) var selectedIndex: Int = 0 {
        didSet {
            onUpdateUI?() // Báo cho VC biết mỗi khi dữ liệu thay đổi
        }
    }
    
    // Closure để binding với View Controller
    var onUpdateUI: (() -> Void)?
    
    // MARK: - Actions
    func selectItem(at index: Int) {
        guard index >= 0 && index < ratios.count else { return }
        selectedIndex = index
    }
    
    // MARK: - Helper for View
    var currentRatio: CGFloat {
        return ratios[selectedIndex]
    }
    
    func isRowSelected(at index: Int) -> Bool {
        return index == selectedIndex
    }
}
