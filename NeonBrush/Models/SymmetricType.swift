//
//  SymmetricType.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 3/2/26.
//

import Foundation

enum SymmetricType: Int, CaseIterable {
    case none = 0           // No symmetry
    case horizontal = 1     // 1 horizontal line (2 parts)
    case vertical = 2       // 1 vertical line (2 parts)
    case diagonal2 = 3      // 2 diagonal lines (4 parts)
    case cross = 4          // X shape (4 parts)
    case lines3 = 5         // 3 lines (6 parts)
    case lines4 = 6         // 4 lines (8 parts)
    case circular6 = 7      // Circular 6 segments (12 parts)
    case circular12 = 8     // Circular 12 segments (24 parts)
    
    var displayName: String {
        switch self {
        case .none: return "None"
        case .horizontal: return "Horizontal"
        case .vertical: return "Vertical"
        case .diagonal2: return "2 Lines"
        case .cross: return "Cross"
        case .lines3: return "3 Lines"
        case .lines4: return "4 Lines"
        case .circular6: return "6 Segments"
        case .circular12: return "12 Segments"
        }
    }
    
    var segmentCount: Int {
        switch self {
        case .none: return 1
        case .horizontal, .vertical: return 2
        case .diagonal2, .cross: return 4
        case .lines3: return 6
        case .lines4: return 8
        case .circular6: return 12
        case .circular12: return 24
        }
    }
}
