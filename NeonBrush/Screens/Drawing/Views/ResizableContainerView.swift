import UIKit

class ResizableContainerView: UIView, UIGestureRecognizerDelegate {
    
    private let imageView = UIImageView()
    private let borderLayer = CAShapeLayer()
    
    // 4 nút góc
    let cornerTL = UIView()
    let cornerTR = UIView()
    let cornerBL = UIView()
    let cornerBR = UIView()
    
    private let cornerSize: CGFloat = 30.0
    
    // ĐÃ SỬA: Đổi tên từ anchorPoint -> resizeAnchor để tránh trùng với UIView
    private var resizeAnchor: CGPoint?
    
    init(image: UIImage, frame: CGRect) {
        super.init(frame: frame)
        setupView(image: image)
        setupGestures()
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    private func setupView(image: UIImage) {
        backgroundColor = .clear
        
        // Setup ImageView
        imageView.image = image
        imageView.contentMode = .scaleAspectFit
        imageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        imageView.frame = bounds.insetBy(dx: cornerSize/2, dy: cornerSize/2)
        addSubview(imageView)
        
        // Setup Viền
        borderLayer.strokeColor = UIColor.cyan.cgColor
        borderLayer.lineDashPattern = [4, 4]
        borderLayer.fillColor = nil
        borderLayer.lineWidth = 2
        layer.addSublayer(borderLayer)
        
        // Setup 4 góc
        setupCorner(cornerTL, tag: 1) // TL
        setupCorner(cornerTR, tag: 2) // TR
        setupCorner(cornerBL, tag: 3) // BL
        setupCorner(cornerBR, tag: 4) // BR
    }
    
    private func setupCorner(_ corner: UIView, tag: Int) {
        corner.backgroundColor = .cyan
        corner.layer.cornerRadius = cornerSize / 2
        corner.tag = tag
        corner.frame = CGRect(x: 0, y: 0, width: cornerSize, height: cornerSize)
        // Gesture Kéo (Resize)
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handleCornerPan(_:)))
        corner.addGestureRecognizer(pan)
        
        // Gesture Click (Thu nhỏ)
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleCornerTap(_:)))
        corner.addGestureRecognizer(tap)
        
        addSubview(corner)
    }
    
    private func setupGestures() {
        // 1 ngón để di chuyển ảnh
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handleMovePan(_:)))
        addGestureRecognizer(pan)
        
        // Pinch để zoom
        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        addGestureRecognizer(pinch)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let insetBounds = bounds.insetBy(dx: cornerSize/2, dy: cornerSize/2)
        borderLayer.path = UIBezierPath(rect: insetBounds).cgPath
        borderLayer.frame = bounds
        
        cornerTL.center = CGPoint(x: insetBounds.minX, y: insetBounds.minY)
        cornerTR.center = CGPoint(x: insetBounds.maxX, y: insetBounds.minY)
        cornerBL.center = CGPoint(x: insetBounds.minX, y: insetBounds.maxY)
        cornerBR.center = CGPoint(x: insetBounds.maxX, y: insetBounds.maxY)
        
        subviews.filter { $0.tag > 0 }.forEach { bringSubviewToFront($0) }
    }
    func hideControls() {
        // Logic để ẩn các nút nắm kéo hoặc viền của ảnh
        // Ví dụ: borderView.isHidden = true hoặc deleteButton.isHidden = true
        // Đã ẩn các nút điều khiển của ảnh
    }
    
    // --- GESTURE HANDLERS ---
    
    @objc private func handleMovePan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: superview)
        center = CGPoint(x: center.x + translation.x, y: center.y + translation.y)
        gesture.setTranslation(.zero, in: superview)
    }
    
    @objc private func handlePinch(_ gesture: UIPinchGestureRecognizer) {
        if gesture.state == .changed {
            transform = transform.scaledBy(x: gesture.scale, y: gesture.scale)
            gesture.scale = 1.0
        }
    }
    
    @objc private func handleCornerPan(_ gesture: UIPanGestureRecognizer) {
        guard let superView = superview, let cornerView = gesture.view else { return }
        let touchPoint = gesture.location(in: superView)
        
        switch gesture.state {
        case .began:
            // ĐÃ SỬA: Dùng resizeAnchor
            resizeAnchor = getOppositeCornerPoint(currentCornerTag: cornerView.tag)
            
        case .changed:
            guard let anchor = resizeAnchor else { return } // ĐÃ SỬA
            
            // Tính toán khung hình mới
            let minX = min(anchor.x, touchPoint.x)
            let minY = min(anchor.y, touchPoint.y)
            let width = abs(anchor.x - touchPoint.x)
            let height = abs(anchor.y - touchPoint.y)
            
            if width > 50 && height > 50 {
                self.transform = .identity
                self.frame = CGRect(x: minX, y: minY, width: width, height: height)
            }
            
        default:
            resizeAnchor = nil // ĐÃ SỬA
        }
    }
    
    @objc private func handleCornerTap(_ gesture: UITapGestureRecognizer) {
        guard let cornerView = gesture.view else { return }
        
        // Lấy điểm neo
        let anchor = getOppositeCornerPoint(currentCornerTag: cornerView.tag)
        
        // Thu nhỏ 10%
        let currentWidth = bounds.width
        let currentHeight = bounds.height
        let newWidth = currentWidth * 0.9
        let newHeight = currentHeight * 0.9
        
        var newX = frame.origin.x
        var newY = frame.origin.y
        
        // Logic giữ góc neo đứng yên
        if anchor.x > frame.midX { newX = anchor.x - newWidth }
        if anchor.y > frame.midY { newY = anchor.y - newHeight }
        
        UIView.animate(withDuration: 0.2) {
            self.transform = .identity
            self.frame = CGRect(x: newX, y: newY, width: newWidth, height: newHeight)
        }
    }
    
    private func getOppositeCornerPoint(currentCornerTag: Int) -> CGPoint {
        let contentRect = frame.insetBy(dx: cornerSize/2, dy: cornerSize/2)
        switch currentCornerTag {
        case 1: return CGPoint(x: contentRect.maxX, y: contentRect.maxY) // TL -> BR
        case 2: return CGPoint(x: contentRect.minX, y: contentRect.maxY) // TR -> BL
        case 3: return CGPoint(x: contentRect.maxX, y: contentRect.minY) // BL -> TR
        case 4: return CGPoint(x: contentRect.minX, y: contentRect.minY) // BR -> TL
        default: return center
        }
    }
    
    func renderToImage() -> UIImage {
        borderLayer.isHidden = true
        subviews.forEach { $0.isHidden = true }
        imageView.isHidden = false
        
        let renderer = UIGraphicsImageRenderer(bounds: bounds)
        let image = renderer.image { context in
            layer.render(in: context.cgContext)
        }
        
        borderLayer.isHidden = false
        subviews.forEach { $0.isHidden = false }
        
        return image
    }
}
