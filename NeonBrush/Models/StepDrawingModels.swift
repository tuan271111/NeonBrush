//
//  StepDrawingModels.swift
//  NeonBrush
//
//  Created by NeonTeam on 28/1/26.
//

import UIKit

// 1. Một bước vẽ (Chỉ cần ảnh để nhấp nháy)
struct DrawingStep {
    let index: Int                // 1, 2, 3...
    let templateImageName: String // Tên ảnh nét đứt (Ví dụ: "cat_step_1")
}

// 2. Một bài học (Ảnh + Số bước)
struct DrawingLesson {
    let id: String
    let title: String             // "Mèo Cute"
    let thumbnailName: String     // Ảnh đại diện
    let videoName: String
    let steps: [DrawingStep]      // Danh sách các bước
    
    // Helper để hiện label: "8 Steps"
    var stepCountLabel: String {
        return "\(steps.count) Steps"
    }
}

// 3. Danh mục (Ảnh + Tên danh mục)
struct DrawingCategory {
    let title: String             // "Động Vật"
    let coverImageName: String    // Ảnh bìa
    let lessons: [DrawingLesson]  // Danh sách bài
}

// --- MOCK DATA (Dữ liệu giả để test ngay) ---
class MockDataService {
    static let shared = MockDataService()
    
    func getCategories() -> [DrawingCategory] {
        // Tạo bước vẽ giả
        let steps = [
            DrawingStep(index: 1, templateImageName: "cat_step_1"),
            DrawingStep(index: 2, templateImageName: "cat_step_2"),
            DrawingStep(index: 3, templateImageName: "cat_step_3")
        ]
        
        // Tạo bài học giả
        let catLesson = DrawingLesson(id: "cat01", title: "Mèo Con", thumbnailName: "cat_thumb",videoName: "cat_video", steps: steps)
        let dogLesson = DrawingLesson(id: "dog01", title: "Cún Con", thumbnailName: "dog_thumb",videoName: "dog_video", steps: steps)
        
        return [
            DrawingCategory(title: "Animals", coverImageName: "cat_thumb", lessons: [catLesson, dogLesson, catLesson]),
            DrawingCategory(title: "Anime", coverImageName: "anime_cover", lessons: [catLesson]),
            DrawingCategory(title: "Vehicles", coverImageName: "car_cover", lessons: [])
        ]
    }
}
