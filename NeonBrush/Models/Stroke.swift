//
//  Stroke.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import UIKit

struct Stroke {
    var points: [CGPoint]   // Danh sách các điểm ngón tay đi qua
    var color: UIColor     // Màu của nét vẽ
    var width: CGFloat     // Độ dày
    let isEraser: Bool
    let brushType: BrushType
}
