//
//  CanvasView+Touch.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import UIKit

extension CanvasView {
    
    // Transform touch point từ screen → canvas coordinates
    // Để khi zoom thay đổi, nét vẽ vẫn ở đúng vị trí tương đối với template
    private func screenToCanvas(_ point: CGPoint) -> CGPoint {
        // Trừ offset của ContentView trong ContainerView
        let offsetX = contentViewFrame.origin.x
        let offsetY = contentViewFrame.origin.y
        
        // Chia cho zoomScale để có tọa độ canvas (không phụ thuộc zoom)
        let canvasX = (point.x - offsetX) / zoomScale
        let canvasY = (point.y - offsetY) / zoomScale
        
        return CGPoint(x: canvasX, y: canvasY)
    }
    
    func handleTouchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let point = touches.first?.location(in: self) else { return }
        let canvasPoint = screenToCanvas(point)
        currentPoints = [canvasPoint]
        setNeedsDisplay()
    }
    
    func handleTouchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let point = touches.first?.location(in: self) else { return }
        let canvasPoint = screenToCanvas(point)
        currentPoints.append(canvasPoint)
        setNeedsDisplay()
    }
    
    func handleTouchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !currentPoints.isEmpty {
            let newStroke = Stroke(
                points: currentPoints,
                color: strokeColor,
                width: strokeWidth,
                isEraser: false,
                brushType: currentBrushType
            )
            
            strokes.append(newStroke)
            onStrokeFinished?(newStroke)
            currentPoints = []
            setNeedsDisplay()
        }
    }
    
    // Hàm này gọi ké vào handleTouchesEnded cũng được
    func handleTouchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        handleTouchesEnded(touches, with: event)
    }
}
