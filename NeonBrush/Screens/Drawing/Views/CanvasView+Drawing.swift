//
//  CanvasView+Drawing.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import UIKit

extension CanvasView {
    
    // Hàm cầu nối (Bridge)
    func performDraw(in rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        // 1. Vẽ các nét trong lịch sử
        for stroke in strokes {
            drawStrokeLogic(context, stroke: stroke)
        }
        
        // 2. Vẽ nét đang vẽ dở (Preview) - bao gồm các nét đối xứng
        if !currentPoints.isEmpty {
            let previewStroke = Stroke(
                points: currentPoints,
                color: isEraser ? .clear : strokeColor,
                width: strokeWidth,
                isEraser: false,
                brushType: currentBrushType
            )
            drawStrokeLogic(context, stroke: previewStroke)
            
            // Vẽ preview các nét đối xứng
            if symmetricType != .none {
                drawSymmetricPreview(context, points: currentPoints)
            }
        }
    }
    
    // --- BỘ NÃO XỬ LÝ 12 LOẠI CỌ ---
    private func drawStrokeLogic(_ context: CGContext, stroke: Stroke) {
        context.saveGState()
        context.setLineCap(.round)
        context.setLineJoin(.round)
        
        if stroke.isEraser {
            context.setBlendMode(.clear)
            drawSimplePath(context, stroke: stroke)
        } else {
            context.setBlendMode(.normal)
            
            switch stroke.brushType {
            case .neon:
                // Hiệu ứng phát sáng
                context.setShadow(offset: .zero, blur: 10, color: stroke.color.cgColor)
                context.setStrokeColor(stroke.color.cgColor)
                drawSimplePath(context, stroke: stroke)
                
            case .normal:
                context.setStrokeColor(stroke.color.cgColor)
                drawSimplePath(context, stroke: stroke)
                
            case .ziczac:
                context.setLineDash(phase: 0, lengths: [5, 10]) // Nét đứt
                context.setStrokeColor(stroke.color.cgColor)
                drawSimplePath(context, stroke: stroke)
                
            case .dot:
                context.setLineDash(phase: 0, lengths: [1, stroke.width * 2]) // Chấm bi
                context.setStrokeColor(stroke.color.cgColor)
                drawSimplePath(context, stroke: stroke)
                
            // Nhóm vẽ hình (Pattern)
            case .star, .heart, .flower, .leaf, .music, .bubble:
                drawPatternPath(context, stroke: stroke)
                
            // Nhóm đặc biệt
            case .rainbow:
                drawRainbowPath(context, stroke: stroke)
                
            case .glitter:
                drawGlitterPath(context, stroke: stroke)
            }
        }
        context.restoreGState()
    }
    
    // 1. Vẽ nét liền cơ bản
    private func drawSimplePath(_ context: CGContext, stroke: Stroke) {
        guard stroke.points.count > 1 else { return }
        
        let path = UIBezierPath()
        path.move(to: stroke.points[0])
        for i in 1..<stroke.points.count {
            path.addLine(to: stroke.points[i])
        }
        
        context.addPath(path.cgPath)
        context.setLineWidth(stroke.width)
        context.strokePath()
    }
    
    // 2. Vẽ hình (Emoji/Symbol)
    private func drawPatternPath(_ context: CGContext, stroke: Stroke) {
        // Map loại cọ sang Emoji
        let symbols: [BrushType: String] = [
            .star: "⭐", .heart: "❤️", .flower: "🌸",
            .leaf: "🍃", .music: "🎵", .bubble: "🫧"
        ]
        let symbol = symbols[stroke.brushType] ?? "●"
        
        // Vẽ rải rác (Stride)
        let step = max(1, Int(stroke.width / 2)) // Điều chỉnh độ dày đặc
        
        for i in stride(from: 0, to: stroke.points.count, by: 4) { // Mỗi 4 điểm vẽ 1 hình
            let point = stroke.points[i]
            let fontSize = stroke.width * 2.5
            let rectSize = fontSize * 1.3
            let rect = CGRect(x: point.x - rectSize/2, y: point.y - rectSize/2, width: rectSize, height: rectSize)
            
            (symbol as NSString).draw(in: rect, withAttributes: [
                .font: UIFont.systemFont(ofSize: fontSize)
            ])
        }
    }
    
    // 3. Vẽ cầu vồng (Biến đổi màu theo Hue)
    private func drawRainbowPath(_ context: CGContext, stroke: Stroke) {
        guard stroke.points.count > 1 else { return }
        context.setLineWidth(stroke.width)
        
        for i in 0..<stroke.points.count - 1 {
            let point = stroke.points[i]
            let nextPoint = stroke.points[i+1]
            
            let hue = CGFloat(i % 50) / 50.0 // Chu kỳ màu
            let color = UIColor(hue: hue, saturation: 1.0, brightness: 1.0, alpha: 1.0)
            
            context.setStrokeColor(color.cgColor)
            context.move(to: point)
            context.addLine(to: nextPoint)
            context.strokePath()
        }
    }
    
    // 4. Vẽ kim tuyến (Bụi phấn)
    private func drawGlitterPath(_ context: CGContext, stroke: Stroke) {
        context.setFillColor(stroke.color.cgColor)
        for point in stroke.points {
            // Vẽ ngẫu nhiên 2 chấm quanh điểm chính
            for _ in 0..<2 {
                let dx = CGFloat.random(in: -stroke.width...stroke.width)
                let dy = CGFloat.random(in: -stroke.width...stroke.width)
                let size = CGFloat.random(in: 1...3)
                let rect = CGRect(x: point.x + dx, y: point.y + dy, width: size, height: size)
                context.fillEllipse(in: rect)
            }
        }
    }
    
    // 5. Vẽ preview các nét đối xứng real-time
    private func drawSymmetricPreview(_ context: CGContext, points: [CGPoint]) {
        let segmentCount = symmetricType.segmentCount
        
        // Tạo mảng điểm cho mỗi segment
        var segmentPoints: [[CGPoint]] = Array(repeating: [], count: segmentCount)
        
        // Tính các điểm đối xứng cho mỗi điểm
        for point in points {
            let mirrorPoints = getMirrorPoints(for: point)
            for (index, mirrorPoint) in mirrorPoints.enumerated() {
                if index < segmentCount {
                    segmentPoints[index].append(mirrorPoint)
                }
            }
        }
        
        // Vẽ các stroke đối xứng (bỏ segment 0 vì đã vẽ ở trên)
        for i in 1..<segmentCount {
            if !segmentPoints[i].isEmpty {
                let symmetricStroke = Stroke(
                    points: segmentPoints[i],
                    color: strokeColor,
                    width: strokeWidth,
                    isEraser: false,
                    brushType: currentBrushType
                )
                drawStrokeLogic(context, stroke: symmetricStroke)
            }
        }
    }
    
    // Helper: Tính các điểm đối xứng (copy từ CanvasView+Touch.swift)
    private func getMirrorPoints(for point: CGPoint) -> [CGPoint] {
        let centerX = bounds.width / 2
        let centerY = bounds.height / 2
        
        switch symmetricType {
        case .none:
            return [point]
            
        case .horizontal:
            let mirrorY = 2 * centerY - point.y
            return [point, CGPoint(x: point.x, y: mirrorY)]
            
        case .vertical:
            let mirrorX = 2 * centerX - point.x
            return [point, CGPoint(x: mirrorX, y: point.y)]
            
        case .diagonal2:
            let mirrorX = 2 * centerX - point.x
            let mirrorY = 2 * centerY - point.y
            return [
                point,
                CGPoint(x: mirrorX, y: point.y),
                CGPoint(x: point.x, y: mirrorY),
                CGPoint(x: mirrorX, y: mirrorY)
            ]
            
        case .cross:
            let dx = point.x - centerX
            let dy = point.y - centerY
            return [
                point,
                CGPoint(x: centerX - dx, y: centerY + dy),
                CGPoint(x: centerX + dy, y: centerY + dx),
                CGPoint(x: centerX - dy, y: centerY - dx)
            ]
            
        case .lines3:
            return getRotationalMirrorPoints(for: point, segments: 6)
            
        case .lines4:
            return getRotationalMirrorPoints(for: point, segments: 8)
            
        case .circular6:
            return getRotationalMirrorPoints(for: point, segments: 12)
            
        case .circular12:
            return getRotationalMirrorPoints(for: point, segments: 24)
        }
    }
    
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
}
