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
    
    // Tính các điểm đối xứng dựa trên symmetricType
    private func getMirrorPoints(for point: CGPoint) -> [CGPoint] {
        let centerX = bounds.width / 2
        let centerY = bounds.height / 2
        
        switch symmetricType {
        case .none:
            return [point]
            
        case .horizontal:
            // Gương ngang (trên-dưới)
            let mirrorY = 2 * centerY - point.y
            return [point, CGPoint(x: point.x, y: mirrorY)]
            
        case .vertical:
            // Gương dọc (trái-phải)
            let mirrorX = 2 * centerX - point.x
            return [point, CGPoint(x: mirrorX, y: point.y)]
            
        case .diagonal2:
            // 2 đường chéo (4 phần)
            let mirrorX = 2 * centerX - point.x
            let mirrorY = 2 * centerY - point.y
            return [
                point,
                CGPoint(x: mirrorX, y: point.y),
                CGPoint(x: point.x, y: mirrorY),
                CGPoint(x: mirrorX, y: mirrorY)
            ]
            
        case .cross:
            // Hình chữ X (4 phần)
            let dx = point.x - centerX
            let dy = point.y - centerY
            return [
                point,
                CGPoint(x: centerX - dx, y: centerY + dy),
                CGPoint(x: centerX + dy, y: centerY + dx),
                CGPoint(x: centerX - dy, y: centerY - dx)
            ]
            
        case .lines3:
            // 3 đường (6 phần) - 60 độ
            return getRotationalMirrorPoints(for: point, segments: 6)
            
        case .lines4:
            // 4 đường (8 phần) - 45 độ
            return getRotationalMirrorPoints(for: point, segments: 8)
            
        case .circular6:
            // 6 segments (12 phần) - 30 độ
            return getRotationalMirrorPoints(for: point, segments: 12)
            
        case .circular12:
            // 12 segments (24 phần) - 15 độ
            return getRotationalMirrorPoints(for: point, segments: 24)
        }
    }
    
    // Helper: Tính điểm đối xứng xoay vòng
    private func getRotationalMirrorPoints(for point: CGPoint, segments: Int) -> [CGPoint] {
        let centerX = bounds.width / 2
        let centerY = bounds.height / 2
        
        let dx = point.x - centerX
        let dy = point.y - centerY
        
        var points: [CGPoint] = []
        let angleStep = 2 * .pi / CGFloat(segments)
        
        for i in 0..<segments {
            let angle = angleStep * CGFloat(i)
            let cosAngle = cos(angle)
            let sinAngle = sin(angle)
            
            let rotatedX = centerX + dx * cosAngle - dy * sinAngle
            let rotatedY = centerY + dx * sinAngle + dy * cosAngle
            
            points.append(CGPoint(x: rotatedX, y: rotatedY))
        }
        
        return points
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
            // Tạo stroke cho điểm gốc
            let newStroke = Stroke(
                points: currentPoints,
                color: strokeColor,
                width: strokeWidth,
                isEraser: false,
                brushType: currentBrushType
            )
            
            strokes.append(newStroke)
            onStrokeFinished?(newStroke)
            
            // Nếu có symmetry, tạo các stroke đối xứng
            if symmetricType != .none {
                createSymmetricStrokes(from: currentPoints)
            }
            
            currentPoints = []
            setNeedsDisplay()
        }
    }
    
    // Tạo các stroke đối xứng
    private func createSymmetricStrokes(from points: [CGPoint]) {
        // Lấy số lượng segments
        let segmentCount = symmetricType.segmentCount
        
        // Tạo mảng điểm cho mỗi segment
        var segmentPoints: [[CGPoint]] = Array(repeating: [], count: segmentCount)
        
        // Với mỗi điểm trong stroke gốc, tính các điểm đối xứng
        for point in points {
            let mirrorPoints = getMirrorPoints(for: point)
            for (index, mirrorPoint) in mirrorPoints.enumerated() {
                if index < segmentCount {
                    segmentPoints[index].append(mirrorPoint)
                }
            }
        }
        
        // Tạo stroke cho mỗi segment (bỏ segment 0 vì đã có stroke gốc)
        for i in 1..<segmentCount {
            if !segmentPoints[i].isEmpty {
                let symmetricStroke = Stroke(
                    points: segmentPoints[i],
                    color: strokeColor,
                    width: strokeWidth,
                    isEraser: false,
                    brushType: currentBrushType
                )
                strokes.append(symmetricStroke)
                onStrokeFinished?(symmetricStroke)
            }
        }
    }
    
    // Hàm này gọi ké vào handleTouchesEnded cũng được
    func handleTouchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        handleTouchesEnded(touches, with: event)
    }
}
