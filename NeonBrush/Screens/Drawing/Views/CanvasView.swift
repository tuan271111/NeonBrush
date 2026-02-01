//
//  CanvasView.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import UIKit

class CanvasView: UIView {
    
    // --- 1. CALLBACK ---
    var onStrokeFinished: ((Stroke) -> Void)?
    
    // --- 2. DỮ LIỆU HIỆN THỊ (History) ---
    var strokes: [Stroke] = [] {
        didSet {
            setNeedsDisplay() // Vẽ lại ngay khi có dữ liệu mới
        }
    }
    
    // --- 3. CẤU HÌNH VẼ ---
    var strokeColor: UIColor = .cyan
    var strokeWidth: CGFloat = 5.0
    var isEraser: Bool = false
    var currentBrushType: BrushType = .neon
    var isRandomColor: Bool = true
    
    // Biến này để internal (bỏ private) để Extension Touch truy cập được
    var currentPoints: [CGPoint] = []
    
    // --- 4. TRANSFORM INFO (Quan trọng cho zoom!) ---
    var contentViewFrame: CGRect = .zero // Frame của ContentView (đang zoom)
    var zoomScale: CGFloat = 1.0 // Zoom scale hiện tại
    
    // --- 5. Reference đến ScrollView để forward gesture ---
    weak var scrollViewForZoom: UIScrollView?
    
    // Flag để biết khi nào đang trong multi-touch gesture (zoom/pan)
    private var isMultiTouchGesture = false
    private var pinchGesture: UIPinchGestureRecognizer?
    private var panGesture: UIPanGestureRecognizer?
    
    // --- INIT ---
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupGestures()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupGestures()
    }
    
    private func setupGestures() {
        backgroundColor = .clear
        
        // Pinch gesture cho zoom
        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        pinch.delegate = self
        addGestureRecognizer(pinch)
        pinchGesture = pinch
        
        // Pan gesture cho scroll (2 ngón)
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        pan.minimumNumberOfTouches = 2
        pan.maximumNumberOfTouches = 2
        pan.delegate = self
        addGestureRecognizer(pan)
        panGesture = pan
    }
    
    @objc private func handlePinch(_ gesture: UIPinchGestureRecognizer) {
        guard let scrollView = scrollViewForZoom else { return }
        
        if gesture.state == .began || gesture.state == .changed {
            let newScale = scrollView.zoomScale * gesture.scale
            scrollView.zoomScale = min(max(newScale, scrollView.minimumZoomScale), scrollView.maximumZoomScale)
            gesture.scale = 1.0
        }
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let scrollView = scrollViewForZoom else { return }
        
        if gesture.state == .began || gesture.state == .changed {
            let translation = gesture.translation(in: self)
            var newOffset = scrollView.contentOffset
            newOffset.x -= translation.x
            newOffset.y -= translation.y
            
            // Clamp offset
            let maxOffsetX = max(0, scrollView.contentSize.width - scrollView.bounds.width)
            let maxOffsetY = max(0, scrollView.contentSize.height - scrollView.bounds.height)
            newOffset.x = min(max(0, newOffset.x), maxOffsetX)
            newOffset.y = min(max(0, newOffset.y), maxOffsetY)
            
            scrollView.contentOffset = newOffset
            gesture.setTranslation(.zero, in: self)
        }
    }
    
    // ==========================================
    // MARK: - CẦU NỐI (BRIDGE) QUAN TRỌNG 👇
    // ==========================================
    
    // 1. Cầu nối VẼ (Gọi sang file CanvasView+Drawing.swift)
    override func draw(_ rect: CGRect) {
        // Transform từ canvas coordinates → screen coordinates
        // Để nét vẽ zoom cùng với template
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        context.saveGState()
        
        // 1. Dịch đến vị trí của ContentView
        context.translateBy(x: contentViewFrame.origin.x, y: contentViewFrame.origin.y)
        
        // 2. Scale theo zoomScale hiện tại
        context.scaleBy(x: zoomScale, y: zoomScale)
        
        // 3. Vẽ (tọa độ đã là canvas coords)
        performDraw(in: rect)
        
        context.restoreGState()
    }
    
    // 2. Cầu nối CẢM ỨNG (Gọi sang file CanvasView+Touch.swift)
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        // Nếu là 2+ ngón (zoom/pan), pass through cho ScrollView
        if touches.count > 1 || event?.allTouches?.count ?? 0 > 1 {
            isMultiTouchGesture = true
            // Không gọi super, để gesture recognizer của ScrollView nhận
            return
        }
        isMultiTouchGesture = false
        handleTouchesBegan(touches, with: event)
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if isMultiTouchGesture {
            return
        }
        handleTouchesMoved(touches, with: event)
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if isMultiTouchGesture {
            isMultiTouchGesture = false
            return
        }
        handleTouchesEnded(touches, with: event)
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        isMultiTouchGesture = false
        handleTouchesCancelled(touches, with: event)
    }
}

// MARK: - UIGestureRecognizerDelegate
extension CanvasView: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        // Cho phép pinch và pan hoạt động cùng lúc
        return true
    }
}
