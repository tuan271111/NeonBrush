//
//  BrushType.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 22/1/26.
//

import UIKit

enum BrushType: String, CaseIterable {
    case neon, normal, rainbow, glitter, ziczac
    case star, heart, flower, leaf, music, dot, bubble
    
    var title: String {
        switch self {
        case .neon: return "Neon"
        case .normal: return "Thường"
        case .rainbow: return "Cầu vồng"
        case .glitter: return "Kim tuyến"
        case .ziczac: return "Ziczac"
        case .star: return "Ngôi sao"
        case .heart: return "Trái tim"
        case .flower: return "Hoa"
        case .leaf: return "Lá"
        case .music: return "Âm nhạc"
        case .dot: return "Chấm"
        case .bubble: return "Bong Bóng"
        default: return self.rawValue.capitalized
        }
    }
    
    var iconName: String {
        return "ic_brush_\(self.rawValue)"
    }
}
