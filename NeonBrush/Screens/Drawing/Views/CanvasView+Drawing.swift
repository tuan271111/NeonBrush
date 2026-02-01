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
        
        // 2. Vẽ nét đang vẽ dở (Preview)
        if !currentPoints.isEmpty {
            let previewStroke = Stroke(
                points: currentPoints,
                color: isEraser ? .clear : strokeColor,
                width: strokeWidth,
                isEraser: false,
                brushType: currentBrushType // <-- Quan trọng: lấy cọ hiện tại
            )
            drawStrokeLogic(context, stroke: previewStroke)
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
}
