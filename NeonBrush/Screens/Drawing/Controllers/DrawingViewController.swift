//
//  DrawingViewController.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import UIKit
import PhotosUI

class DrawingViewController: UIViewController {
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var canvasView: CanvasView!
    @IBOutlet weak var backgroundImageView: UIImageView! // Layer 1 (Đáy)
    @IBOutlet weak var userPhotoImageView: UIImageView!  // Layer 2 (Giữa - MỚI)
    @IBOutlet weak var settingsToolView: UIView!
    @IBOutlet weak var opacitySlider: UISlider!
    
    @IBOutlet weak var sizeSlider: UISlider!
    
    
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var contentView: UIView! // ← MỚI: View chứa 3 layer (background, userPhoto, canvas)
    
    @IBOutlet weak var containerWidthConstraint: NSLayoutConstraint!
    
    @IBOutlet weak var containerHeightConstraint: NSLayoutConstraint!
    
    // Constraints động cho ContentView (sẽ tạo bằng code)
    private var contentWidthConstraint: NSLayoutConstraint?
    private var contentHeightConstraint: NSLayoutConstraint?
    
    // Flag để chỉ setup canvas size 1 lần
    private var hasSetupCanvasSize = false
    
    var viewModel: DrawingViewModel!
    weak var coordinator: AppCoordinator?
    var currentResizableView: ResizableContainerView?
    var canvasRatio: CGFloat = 1.0 // Mặc định là 1:1 (Vuông)
    var selectedSymmetric: SymmetricType = .none // Loại nét vẽ đối xứng
    
    override func viewDidLoad() {
            super.viewDidLoad()
            // 1. Safety Check
            guard viewModel != nil else {
                fatalError("Lỗi: Chưa Inject ViewModel cho DrawingViewController")
            }
        
            setupUI()
            setupBinding()
            setupGradientBackground()
            setupSaveButtonGradient()
            setupFigmaSlider()
            setupGestures()
            setupContainerGradientBorder()
            
            // XỬ LÝ ẢNH MẪU (TEMPLATE) 📸
            if let templateName = viewModel.initialTemplateName {
                if let originalImage = UIImage(named: templateName) {
                    backgroundImageView.image = originalImage
                    backgroundImageView.contentMode = .scaleAspectFit
                    backgroundImageView.backgroundColor = .clear
                }
            }
            
            opacitySlider.minimumValue = 0.0
            opacitySlider.maximumValue = 1.0
            opacitySlider.value = 1.0
            backgroundImageView.alpha = CGFloat(opacitySlider.value)
        }
        
        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            navigationController?.interactivePopGestureRecognizer?.isEnabled = false
            navigationController?.setNavigationBarHidden(true, animated: animated)
        }
        
        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            navigationController?.interactivePopGestureRecognizer?.isEnabled = true
            navigationController?.setNavigationBarHidden(false, animated: animated)
        }

        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            
            // 1. Update Gradient Background
            if let gradient = view.layer.sublayers?.first as? CAGradientLayer {
                gradient.frame = view.bounds
            }
            
            // 2. Setup Canvas Size CHỈ LẦN ĐẦU
            // Sau đó user có thể zoom tự do, không bị reset
            if !hasSetupCanvasSize {
                setupCanvasSize()
                hasSetupCanvasSize = true
            }
        }

        // MARK: - Setup Methods
        private func setupUI() {
            // 1. Setup ScrollView
            scrollView.delegate = self
            scrollView.minimumZoomScale = 0.1 // Cho phép zoom nhỏ hơn
            scrollView.maximumZoomScale = 5.0
            scrollView.zoomScale = 1.0
            scrollView.bouncesZoom = true
            scrollView.bounces = true
            scrollView.showsHorizontalScrollIndicator = false
            scrollView.showsVerticalScrollIndicator = false
            
            // ✅ QUAN TRỌNG: Tắt scroll khi đang vẽ
            scrollView.isScrollEnabled = true // Cho phép scroll bằng tay khi không vẽ
            scrollView.panGestureRecognizer.minimumNumberOfTouches = 2 // Chỉ scroll khi dùng 2 ngón
            
            // 2. Setup ContentView constraints động
            setupContentViewConstraints()
            
            // 3. CanvasView nằm NGOÀI ScrollView (trong ContainerView) để vẽ toàn màn hình
            // Đảm bảo CanvasView ở trên cùng trong ContainerView
            containerView.bringSubviewToFront(canvasView)
            
            // 4. Setup Canvas - QUAN TRỌNG!
            canvasView.backgroundColor = .clear
            canvasView.isOpaque = false
            canvasView.clipsToBounds = false
            canvasView.isUserInteractionEnabled = true
            
            // 5. QUAN TRỌNG: Gán reference của ScrollView cho CanvasView để forward zoom gesture
            canvasView.scrollViewForZoom = scrollView
            
            // 6. Khởi tạo transform info cho CanvasView
            canvasView.zoomScale = scrollView.zoomScale
            // Convert contentView frame sang ContainerView coordinate system
            let contentFrameInContainer = scrollView.convert(contentView.frame, to: containerView)
            canvasView.contentViewFrame = contentFrameInContainer
            
            // 7. Setup 3 layers trong ContentView
            backgroundImageView.clipsToBounds = false
            userPhotoImageView.clipsToBounds = false
            
            // 8. Setup Canvas callback
            canvasView.onStrokeFinished = { [weak self] newStroke in
                self?.viewModel.addNewStroke(newStroke)
            }
        }
        
        // Tạo constraint động cho ContentView
        private func setupContentViewConstraints() {
            // Xóa constraint cũ nếu có
            contentWidthConstraint?.isActive = false
            contentHeightConstraint?.isActive = false
            
            // Tạo constraint mới: ContentView match với ContainerView
            contentWidthConstraint = contentView.widthAnchor.constraint(equalTo: containerView.widthAnchor)
            contentHeightConstraint = contentView.heightAnchor.constraint(equalTo: containerView.heightAnchor)
            
            contentWidthConstraint?.isActive = true
            contentHeightConstraint?.isActive = true
        }

        private func setupBinding() {
            viewModel.onStrokesChanged = { [weak self] newStrokes in
                self?.canvasView.strokes = newStrokes
            }
        }

        private func setupGestures() {
            let tapOutside = UITapGestureRecognizer(target: self, action: #selector(handleTapOutside))
            tapOutside.cancelsTouchesInView = false
            tapOutside.delegate = self
            view.addGestureRecognizer(tapOutside)
        }

        // MARK: - 📐 LOGIC TÍNH TOÁN KHUNG TRANH
        func setupCanvasSize() {
            // Safety check: Chỉ setup lần đầu
            guard !hasSetupCanvasSize else { return }
            
            view.layoutIfNeeded()
            
            let screenWidth = view.bounds.width
            let screenHeight = view.bounds.height
            
            guard screenWidth > 0, screenHeight > 0 else { return }
            
            // Sử dụng ViewModel để tính toán kích thước canvas
            let canvasSize = viewModel.calculateCanvasSize(
                screenWidth: screenWidth,
                screenHeight: screenHeight,
                ratio: canvasRatio
            )
            
            // Cập nhật Constraints
            if let wConstraint = containerWidthConstraint, let hConstraint = containerHeightConstraint {
                if abs(wConstraint.constant - canvasSize.width) > 1 || abs(hConstraint.constant - canvasSize.height) > 1 {
                    wConstraint.constant = canvasSize.width
                    hConstraint.constant = canvasSize.height
                    
                    UIView.performWithoutAnimation {
                        view.layoutIfNeeded()
                    }
                    
                    centerContentInScrollView()
                    
                    // Cập nhật gradient border theo size mới
                    updateContainerGradientBorder()
                }
            }
        }

    func centerContentInScrollView() {
        let boundsSize = scrollView.bounds.size
        var contentsFrame = contentView.frame
        
        // Tính toán frame thực tế sau khi zoom
        let scale = scrollView.zoomScale
        contentsFrame.size.width *= scale
        contentsFrame.size.height *= scale

        var top: CGFloat = 0
        var left: CGFloat = 0

        // Căn giữa theo chiều ngang nếu content nhỏ hơn ScrollView
        if contentsFrame.width < boundsSize.width {
            left = (boundsSize.width - contentsFrame.width) / 2.0
        }

        // Căn giữa theo chiều dọc nếu content nhỏ hơn ScrollView
        if contentsFrame.height < boundsSize.height {
            top = (boundsSize.height - contentsFrame.height) / 2.0
        }

        // Set contentInset để căn giữa
        scrollView.contentInset = UIEdgeInsets(top: top, left: left, bottom: top, right: left)
    }

        @objc func handleTapOutside(_ gesture: UITapGestureRecognizer) {
            if let resizable = currentResizableView {
                resizable.hideControls()
                currentResizableView = nil
            }
        }
        
        // MARK: - Figma Styles
        func setupGradientBackground() {
            let gradientLayer = CAGradientLayer()
            gradientLayer.type = .radial
            gradientLayer.colors = [
                UIColor(red: 0.18, green: 0.08, blue: 0.37, alpha: 1.0).cgColor,
                UIColor(red: 0.08, green: 0.02, blue: 0.15, alpha: 1.0).cgColor
            ]
            gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.5)
            gradientLayer.endPoint = CGPoint(x: 1.0, y: 1.0)
            gradientLayer.frame = view.bounds
            view.layer.insertSublayer(gradientLayer, at: 0)
        }

        func setupFigmaSlider() {
            sizeSlider.maximumTrackTintColor = .white
            let rect = CGRect(x: 0, y: 0, width: sizeSlider.bounds.width, height: 4)
            let gradient = sizeSlider.applyFigmaGradient()
            gradient.frame = rect
            gradient.cornerRadius = 2
            UIGraphicsBeginImageContext(rect.size)
            gradient.render(in: UIGraphicsGetCurrentContext()!)
            let trackImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            sizeSlider.setMinimumTrackImage(trackImage?.resizableImage(withCapInsets: .zero), for: .normal)
            sizeSlider.setThumbImage(UIImage(named: "ic_thumb_gradient"), for: .normal)
        }
        
        func setupSaveButtonGradient() {
            let gradientLayer = CAGradientLayer()
            gradientLayer.colors = [
                UIColor(red: 0.137, green: 0.271, blue: 0.855, alpha: 1.0).cgColor,
                UIColor(red: 0.867, green: 0.043, blue: 0.478, alpha: 1.0).cgColor
            ]
            gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
            gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
            gradientLayer.frame = saveButton.bounds
            gradientLayer.cornerRadius = saveButton.frame.height / 2
            saveButton.layer.insertSublayer(gradientLayer, at: 0)
            saveButton.clipsToBounds = true
            saveButton.setTitleColor(.white, for: .normal)
        }
    
    // Gradient border cho Container (xanh → hồng)
    private var gradientBorderLayer: CAGradientLayer?
    
    func setupContainerGradientBorder() {
        // Xóa layer cũ nếu có
        gradientBorderLayer?.removeFromSuperlayer()
        
        let gradient = CAGradientLayer()
        gradient.frame = containerView.bounds
        gradient.colors = [
            UIColor(red: 0.2, green: 0.4, blue: 1.0, alpha: 1.0).cgColor,  // Xanh dương
            UIColor(red: 0.9, green: 0.2, blue: 0.5, alpha: 1.0).cgColor   // Hồng
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.cornerRadius = 8
        
        // Tạo mask để chỉ hiện viền
        let shapeLayer = CAShapeLayer()
        shapeLayer.lineWidth = 2
        shapeLayer.path = UIBezierPath(roundedRect: containerView.bounds, cornerRadius: 8).cgPath
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.strokeColor = UIColor.white.cgColor
        
        gradient.mask = shapeLayer
        
        containerView.layer.addSublayer(gradient)
        gradientBorderLayer = gradient
    }
    
    func updateContainerGradientBorder() {
        gradientBorderLayer?.frame = containerView.bounds
        (gradientBorderLayer?.mask as? CAShapeLayer)?.path = UIBezierPath(roundedRect: containerView.bounds, cornerRadius: 8).cgPath
    }
}

// MARK: - UIScrollViewDelegate
extension DrawingViewController: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        // ✅ QUAN TRỌNG: Zoom ContentView, KHÔNG zoom ContainerView
        // ContainerView (khung tím) phải cố định, chỉ zoom nội dung bên trong
        return contentView
    }
    
    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        centerContentInScrollView()
        
        // QUAN TRỌNG: Convert contentView frame sang ContainerView coordinate system
        // Vì CanvasView nằm trong ContainerView, cần biết ContentView ở đâu trong ContainerView
        let contentFrameInContainer = scrollView.convert(contentView.frame, to: containerView)
        
        // Update CanvasView with zoom/pan state for coordinate transformation
        canvasView.zoomScale = scrollView.zoomScale
        canvasView.contentViewFrame = contentFrameInContainer
        
        // Vẽ lại CanvasView để nét vẽ hiển thị đúng vị trí mới
        canvasView.setNeedsDisplay()
    }
    
}

// MARK: - UIGestureRecognizerDelegate
extension DrawingViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if currentResizableView == nil {
            return false
        }
        if let resizableView = currentResizableView, resizableView.frame.contains(touch.location(in: self.view)) {
            return false
        }
        return true
    }
    
    // MARK: - Symmetric Selector
    @IBAction func symmetricButtonTapped(_ sender: UIButton) {
        showSymmetricSelector()
    }
    
    // MARK: - Video Export
    @IBAction func videoButtonTapped(_ sender: UIButton) {
        print("🎬 Video button tapped")
        
        // Kiểm tra có nét vẽ không
        guard !canvasView.strokes.isEmpty else {
            showAlert(title: "No Drawing", message: "Please draw something first before creating a video.")
            return
        }
        
        // Hiện loading indicator
        let loadingAlert = UIAlertController(title: "Generating Video", message: "Please wait...", preferredStyle: .alert)
        present(loadingAlert, animated: true)
        
        // Tạo video từ strokes
        let canvasSize = contentView.bounds.size
        let bgImage = backgroundImageView.image
        
        VideoGenerator.generateVideo(
            strokes: canvasView.strokes,
            canvasSize: canvasSize,
            backgroundColor: .clear,
            backgroundImage: bgImage,
            fps: 30,
            speedMultiplier: 2.0
        ) { [weak self] result in
            loadingAlert.dismiss(animated: true) {
                switch result {
                case .success(let videoURL):
                    print("✅ Video generated: \(videoURL)")
                    self?.showReviewVideo(videoURL: videoURL, canvasSize: canvasSize)
                    
                case .failure(let error):
                    print("❌ Video generation failed: \(error)")
                    self?.showAlert(title: "Error", message: "Failed to generate video: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func showReviewVideo(videoURL: URL, canvasSize: CGSize) {
        // Gọi coordinator để chuyển sang ReviewVideoViewController
        coordinator?.showReviewVideo(videoURL: videoURL, canvasSize: canvasSize, canvasRatio: canvasRatio)
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func showSymmetricSelector() {
        let storyboard = UIStoryboard(name: "SymmetricSelector", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "SymmetricSelectorViewController") as? SymmetricSelectorViewController else {
            print("❌ Cannot find SymmetricSelectorViewController")
            return
        }
        
        vc.selectedSymmetric = selectedSymmetric
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        
        vc.onSymmetricSelected = { [weak self] selectedType in
            self?.selectedSymmetric = selectedType
            self?.canvasView.symmetricType = selectedType
            print("✅ Selected symmetric type: \(selectedType.displayName)")
        }
        
        present(vc, animated: true)
    }
}

// MARK: - Extensions
extension UIView {
    func applyFigmaGradient(colors: [UIColor] = [UIColor(hex: "#2345DA"), UIColor(hex: "#DD0B7A")]) -> CAGradientLayer {
        let gradient = CAGradientLayer()
        gradient.colors = colors.map { $0.cgColor }
        gradient.startPoint = CGPoint(x: 0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1, y: 0.5)
        return gradient
    }
}

extension UIColor {
    convenience init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        self.init(red: CGFloat((rgb & 0xFF0000) >> 16) / 255.0,
                  green: CGFloat((rgb & 0x00FF00) >> 8) / 255.0,
                  blue: CGFloat(rgb & 0x0000FF) / 255.0, alpha: 1.0)
    }
}

