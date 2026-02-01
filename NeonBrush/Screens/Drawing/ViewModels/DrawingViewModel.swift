//
//  DrawingViewModel.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import UIKit

// --- ĐỊNH NGHĨA ACTION ---
enum DrawingAction {
    case stroke(Stroke)      // Lưu trữ nét vẽ vừa vẽ/xóa
    case image(UIImage?)     // Lưu trữ tấm ảnh tại thời điểm đó
}

class DrawingViewModel {
    
    // --- DEPENDENCY INJECTION ---
    private let storageService: StorageServiceProtocol
    
    init(storageService: StorageServiceProtocol) {
        self.storageService = storageService
    }
    
    // --- 1. CALLBACKS ---
    var onStrokesChanged: (([Stroke]) -> Void)?
    var onNavigateToPreview: ((URL) -> Void)?
    var onSaveError: ((String) -> Void)?
    var initialTemplateName: String?
    var canvasRatio: CGFloat?
    
    // --- 2. DỮ LIỆU HIỆN TẠI (Current State) ---
    private(set) var strokes: [Stroke] = [] {
        didSet {
            onStrokesChanged?(strokes)
        }
    }
    
    // --- 3. QUẢN LÝ LỊCH SỬ ---
    private var historyStack: [DrawingAction] = []
    private var redoStack: [DrawingAction] = []
    
    // --- CÔNG CỤ (SETTINGS) ---
    var currentColor: UIColor = .cyan
    var currentWidth: CGFloat = 5.0
    var isEraser: Bool = false
    var selectedColor: UIColor = .cyan
    var currentBrushType: BrushType = .neon
    var isRandomColor: Bool = true
    
    // MARK: - Canvas Size Calculation
    
    struct CanvasSize {
        let width: CGFloat
        let height: CGFloat
    }
    
    /// Tính toán kích thước canvas dựa trên tỷ lệ và không gian khả dụng
    func calculateCanvasSize(screenWidth: CGFloat, screenHeight: CGFloat, ratio: CGFloat) -> CanvasSize {
        let topBarHeight: CGFloat = 60
        let bottomBarHeight: CGFloat = 150
        let verticalPadding: CGFloat = 80 // Tăng từ 40 lên 80 để frame 9:16 không sát slider
        let horizontalPadding: CGFloat = 40
        
        let availableHeight = screenHeight - topBarHeight - bottomBarHeight - verticalPadding
        let availableWidth = screenWidth - horizontalPadding
        
        let maxWidth = min(availableWidth, 600)
        let maxHeight = availableHeight
        
        var newWidth: CGFloat = 0
        var newHeight: CGFloat = 0
        
        // Thử fit theo chiều rộng trước
        let heightIfFitByWidth = maxWidth / ratio
        
        if heightIfFitByWidth <= maxHeight {
            newWidth = maxWidth
            newHeight = heightIfFitByWidth
        } else {
            newHeight = maxHeight
            newWidth = newHeight * ratio
        }
        
        return CanvasSize(width: newWidth, height: newHeight)
    }
    
    func addNewStroke(_ stroke: Stroke) {
        // 1. Lưu vào danh sách hiển thị
        strokes.append(stroke)
        
        // 2. Lưu vào lịch sử Undo (Lưu nguyên đối tượng Stroke)
        historyStack.append(.stroke(stroke))
        
        // 3. Xóa Redo (vẽ mới là mất redo)
        redoStack.removeAll()
    }
    
    // 2. Gọi TRƯỚC KHI thay đổi ảnh (Merge ảnh mới vào)
    func trackImageChange(oldImage: UIImage?, newImage: UIImage?) {
        historyStack.append(.image(oldImage))
        redoStack.removeAll()
    }
    
    // ==========================================
    // MARK: - LOGIC UNDO / REDO
    // ==========================================
    
    func undo(currentImage: UIImage?) -> (action: DrawingAction?, restoreImage: UIImage?) {
        guard let lastAction = historyStack.popLast() else { return (nil, nil) }
        
        switch lastAction {
        case .stroke(let strokeToRemove):
            if !strokes.isEmpty {
                strokes.removeLast()
            }
            redoStack.append(.stroke(strokeToRemove))
            return (.stroke(strokeToRemove), nil)
            
        case .image(let oldImage):
            redoStack.append(.image(currentImage))
            return (.image(oldImage), oldImage)
        }
    }
    
    func redo(currentImage: UIImage?) -> (action: DrawingAction?, restoreImage: UIImage?) {
        guard let nextAction = redoStack.popLast() else { return (nil, nil) }
        
        switch nextAction {
        case .stroke(let strokeToRestore):
            strokes.append(strokeToRestore)
            historyStack.append(.stroke(strokeToRestore))
            return (.stroke(strokeToRestore), nil)
            
        case .image(let futureImage):
            historyStack.append(.image(currentImage))
            return (.image(futureImage), futureImage)
        }
    }
    
    // Helper Check
    func canUndo() -> Bool { !historyStack.isEmpty }
    func canRedo() -> Bool { !redoStack.isEmpty }
    
    func clearCanvas() {
        strokes.removeAll()
        historyStack.removeAll()
        redoStack.removeAll()
        onStrokesChanged?([])
    }
    
    // ==========================================
    // MARK: - LOGIC SAVE
    // ==========================================
    func saveDrawing(image: UIImage, name: String?) {
        // Validate tên
        guard let validName = name, !validName.trimmingCharacters(in: .whitespaces).isEmpty else {
            onSaveError?("Tên tác phẩm không hợp lệ")
            return
        }
        
        // Gọi hàm save mới (Chỉ cần truyền tên, Service tự lo việc thêm đuôi .png và folder)
        let result = storageService.saveImageToDocuments(image: image, name: validName)
        
        switch result {
        case .success(let url):
            storageService.saveImageToPhotoLibrary(image: image)
            onNavigateToPreview?(url)
        case .failure(let error):
            onSaveError?(error.localizedDescription)
        }
    }
}
