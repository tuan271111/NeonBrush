//
//  StepDrawingViewModel.swift
//  NeonBrush
//
//  Created by NeonTeam on 30/1/26.
//

import UIKit

class StepDrawingViewModel {
    
    // 1. Dữ liệu đầu vào (Bắt buộc phải có)
    let lesson: DrawingLesson
    let storageService: StorageServiceProtocol // Dùng Protocol để dễ test, hoặc dùng class StorageService trực tiếp
    
    // 2. Quản lý trạng thái bước vẽ
    var currentStepIndex: Int = 0
    
    // Closure báo lỗi (nếu có)
    var onError: ((String) -> Void)?
    
    // 3. Init: Coordinator sẽ dùng hàm này để bơm dữ liệu vào
    init(lesson: DrawingLesson, storageService: StorageServiceProtocol) {
        self.lesson = lesson
        self.storageService = storageService
    }
    
    // Logic lấy tên ảnh mẫu hiện tại (Ví dụ: "cat_step_1")
    func getCurrentTemplateName() -> String {
        // Giả sử lesson.steps là mảng các tên ảnh ["cat_step_1", "cat_step_2"]
        // Nếu struct DrawingLesson của bạn chưa có mảng steps, hãy tạm thời return lesson.imageName
        if currentStepIndex < lesson.steps.count {
            return lesson.steps[currentStepIndex].templateImageName
        }
        return ""
    }
    
    // Logic lưu ảnh (khi user vẽ xong bước cuối)
    func saveFinalResult(image: UIImage, completion: @escaping (Result<URL, Error>) -> Void) {
        let result = storageService.saveImageToDocuments(image: image, name: "\(lesson.thumbnailName)_Final")
        
        switch result {
        case .success(let url):
            storageService.saveImageToPhotoLibrary(image: image)
            completion(.success(url))
        case .failure(let error):
            completion(.failure(error))
        }
    }
}
