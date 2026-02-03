//
//  VideoGenerator.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 3/2/26.
//

import UIKit
import AVFoundation

class VideoGenerator {
    
    // Tạo video từ strokes với animation
    static func generateVideo(
        strokes: [Stroke],
        canvasSize: CGSize,
        backgroundColor: UIColor = .clear,
        backgroundImage: UIImage? = nil,
        fps: Int = 30,
        speedMultiplier: CGFloat = 1.0,
        completion: @escaping (Result<URL, Error>) -> Void
    ) {
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let videoURL = try createVideoFromStrokes(
                    strokes: strokes,
                    canvasSize: canvasSize,
                    backgroundColor: backgroundColor,
                    backgroundImage: backgroundImage,
                    fps: fps,
                    speedMultiplier: speedMultiplier
                )
                DispatchQueue.main.async {
                    completion(.success(videoURL))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    private static func createVideoFromStrokes(
        strokes: [Stroke],
        canvasSize: CGSize,
        backgroundColor: UIColor,
        backgroundImage: UIImage?,
        fps: Int,
        speedMultiplier: CGFloat
    ) throws -> URL {
        
        // Tạo file URL tạm thời
        let outputURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("drawing_video_\(Date().timeIntervalSince1970).mp4")
        
        // Xóa file cũ nếu tồn tại
        try? FileManager.default.removeItem(at: outputURL)
        
        // Setup AVAssetWriter
        let writer = try AVAssetWriter(outputURL: outputURL, fileType: .mp4)
        
        let videoSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: canvasSize.width,
            AVVideoHeightKey: canvasSize.height
        ]
        
        let writerInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(
            assetWriterInput: writerInput,
            sourcePixelBufferAttributes: [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
                kCVPixelBufferWidthKey as String: canvasSize.width,
                kCVPixelBufferHeightKey as String: canvasSize.height
            ]
        )
        
        writer.add(writerInput)
        writer.startWriting()
        writer.startSession(atSourceTime: .zero)
        
        // Tính tổng số điểm cần vẽ
        let totalPoints = strokes.reduce(0) { $0 + $1.points.count }
        let frameDuration = CMTime(value: 1, timescale: CMTimeScale(fps))
        
        // Số điểm vẽ mỗi frame (tốc độ)
        let pointsPerFrame = max(1, Int(speedMultiplier * 3))
        
        var currentStrokeIndex = 0
        var currentPointIndex = 0
        var frameCount = 0
        var drawnStrokes: [Stroke] = []
        
        // === THÊM FRAME TRỐNG Ở ĐẦU VIDEO (1 giây) ===
        let emptyFrames = fps // 1 giây trống
        let emptyImage = renderFrame(
            completedStrokes: [],
            currentStroke: nil,
            canvasSize: canvasSize,
            backgroundColor: backgroundColor,
            backgroundImage: backgroundImage
        )
        
        if let pixelBuffer = emptyImage.toPixelBuffer(size: canvasSize) {
            for _ in 0..<emptyFrames {
                let presentationTime = CMTimeMultiply(frameDuration, multiplier: Int32(frameCount))
                
                while !writerInput.isReadyForMoreMediaData {
                    Thread.sleep(forTimeInterval: 0.01)
                }
                
                adaptor.append(pixelBuffer, withPresentationTime: presentationTime)
                frameCount += 1
            }
        }
        // === KẾT THÚC FRAME TRỐNG ===
        
        // Render từng frame
        while currentStrokeIndex < strokes.count {
            autoreleasepool {
                let currentStroke = strokes[currentStrokeIndex]
                
                // Lấy các điểm cho frame này
                let endIndex = min(currentPointIndex + pointsPerFrame, currentStroke.points.count)
                let partialPoints = Array(currentStroke.points[0..<endIndex])
                
                // Tạo stroke partial
                let partialStroke = Stroke(
                    points: partialPoints,
                    color: currentStroke.color,
                    width: currentStroke.width,
                    isEraser: currentStroke.isEraser,
                    brushType: currentStroke.brushType
                )
                
                // Tạo image cho frame
                let image = renderFrame(
                    completedStrokes: drawnStrokes,
                    currentStroke: partialStroke,
                    canvasSize: canvasSize,
                    backgroundColor: backgroundColor,
                    backgroundImage: backgroundImage
                )
                
                // Chuyển UIImage thành CVPixelBuffer
                if let pixelBuffer = image.toPixelBuffer(size: canvasSize) {
                    let presentationTime = CMTimeMultiply(frameDuration, multiplier: Int32(frameCount))
                    
                    while !writerInput.isReadyForMoreMediaData {
                        Thread.sleep(forTimeInterval: 0.01)
                    }
                    
                    adaptor.append(pixelBuffer, withPresentationTime: presentationTime)
                    frameCount += 1
                }
                
                // Cập nhật index
                currentPointIndex = endIndex
                
                if currentPointIndex >= currentStroke.points.count {
                    // Hoàn thành stroke này
                    drawnStrokes.append(currentStroke)
                    currentStrokeIndex += 1
                    currentPointIndex = 0
                }
            }
        }
        
        // Giữ frame cuối trong 1 giây
        let holdFrames = fps
        let lastImage = renderFrame(
            completedStrokes: drawnStrokes,
            currentStroke: nil,
            canvasSize: canvasSize,
            backgroundColor: backgroundColor,
            backgroundImage: backgroundImage
        )
        
        if let pixelBuffer = lastImage.toPixelBuffer(size: canvasSize) {
            for _ in 0..<holdFrames {
                let presentationTime = CMTimeMultiply(frameDuration, multiplier: Int32(frameCount))
                
                while !writerInput.isReadyForMoreMediaData {
                    Thread.sleep(forTimeInterval: 0.01)
                }
                
                adaptor.append(pixelBuffer, withPresentationTime: presentationTime)
                frameCount += 1
            }
        }
        
        // Kết thúc ghi video
        writerInput.markAsFinished()
        
        let semaphore = DispatchSemaphore(value: 0)
        writer.finishWriting {
            semaphore.signal()
        }
        semaphore.wait()
        
        if writer.status == .completed {
            return outputURL
        } else {
            throw writer.error ?? NSError(domain: "VideoGenerator", code: -1, userInfo: [NSLocalizedDescriptionKey: "Unknown error"])
        }
    }
    
    private static func renderFrame(
        completedStrokes: [Stroke],
        currentStroke: Stroke?,
        canvasSize: CGSize,
        backgroundColor: UIColor,
        backgroundImage: UIImage?
    ) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: canvasSize)
        
        return renderer.image { context in
            let ctx = context.cgContext
            
            // Vẽ background
            backgroundColor.setFill()
            ctx.fill(CGRect(origin: .zero, size: canvasSize))
            
            // Vẽ background image nếu có
            if let bgImage = backgroundImage {
                bgImage.draw(in: CGRect(origin: .zero, size: canvasSize))
            }
            
            // Vẽ các stroke đã hoàn thành
            for stroke in completedStrokes {
                drawStroke(ctx, stroke: stroke)
            }
            
            // Vẽ stroke hiện tại
            if let current = currentStroke {
                drawStroke(ctx, stroke: current)
            }
        }
    }
    
    private static func drawStroke(_ context: CGContext, stroke: Stroke) {
        guard stroke.points.count > 1 else { return }
        
        context.saveGState()
        context.setLineCap(.round)
        context.setLineJoin(.round)
        context.setStrokeColor(stroke.color.cgColor)
        context.setLineWidth(stroke.width)
        
        // Vẽ path đơn giản
        let path = UIBezierPath()
        path.move(to: stroke.points[0])
        for i in 1..<stroke.points.count {
            path.addLine(to: stroke.points[i])
        }
        
        // Apply brush effects
        switch stroke.brushType {
        case .neon:
            context.setShadow(offset: .zero, blur: 10, color: stroke.color.cgColor)
        default:
            break
        }
        
        context.addPath(path.cgPath)
        context.strokePath()
        
        context.restoreGState()
    }
}

// MARK: - UIImage Extension
extension UIImage {
    func toPixelBuffer(size: CGSize) -> CVPixelBuffer? {
        let attrs = [
            kCVPixelBufferCGImageCompatibilityKey: kCFBooleanTrue,
            kCVPixelBufferCGBitmapContextCompatibilityKey: kCFBooleanTrue
        ] as CFDictionary
        
        var pixelBuffer: CVPixelBuffer?
        let status = CVPixelBufferCreate(
            kCFAllocatorDefault,
            Int(size.width),
            Int(size.height),
            kCVPixelFormatType_32ARGB,
            attrs,
            &pixelBuffer
        )
        
        guard status == kCVReturnSuccess, let buffer = pixelBuffer else {
            return nil
        }
        
        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
        
        let context = CGContext(
            data: CVPixelBufferGetBaseAddress(buffer),
            width: Int(size.width),
            height: Int(size.height),
            bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue
        )
        
        guard let ctx = context, let cgImage = self.cgImage else {
            return nil
        }
        
        ctx.draw(cgImage, in: CGRect(origin: .zero, size: size))
        
        return buffer
    }
}
