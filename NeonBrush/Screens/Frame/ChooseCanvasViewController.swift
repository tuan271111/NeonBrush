//
//  ChooseCanvasViewController.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 30/1/26.
//

import UIKit

class ChooseCanvasViewController: UIViewController {

    // MARK: - IBOutlets
    // 3 View dòng (Nhớ đặt Tag: 0, 1, 2 trong Storyboard)
    @IBOutlet var rowViews: [UIView]!
    
    // 3 Hộp Preview nhỏ (Nhớ nối dây từ Storyboard)
    @IBOutlet weak var previewBox1: UIView!
    @IBOutlet weak var previewBox2: UIView!
    @IBOutlet weak var previewBox3: UIView!
    
    // 3 Nút Radio (Nhớ đặt Tag: 0, 1, 2 và nối vào Collection này)
    @IBOutlet var radioButtons: [UIButton]!
    
    // Nút Continue
    @IBOutlet weak var continueButton: UIButton!
    
    
    @IBOutlet weak var titleLabel: UILabel!
    
    // MARK: - ViewModel
    var viewModel = ChooseCanvasViewModel()
    var didSelectRatio: ((CGFloat) -> Void)?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        // 1. Setup giao diện (Có dùng Extension)
        setupFigmaBackground()
        setupRowStyles()
        setupContinueButton()
        setupGestures()
        
        
        // 2. Binding ViewModel (MVVM)
        bindViewModel()
        
        // 3. Update UI lần đầu
        updateSelectionUI()
        setupTitleLabel()
    }
    
    // Cập nhật lại khung màu Gradient khi layout thay đổi (xoay màn hình, chạy máy thật)
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // Fix background
        if let bgGradient = view.layer.sublayers?.first as? CAGradientLayer {
            bgGradient.frame = view.bounds
        }
        
        // Fix 3 hộp preview (Dùng vòng lặp cho gọn)
        let previews = [previewBox1, previewBox2, previewBox3]
        for box in previews {
            if let gradient = box?.layer.sublayers?.first as? CAGradientLayer {
                gradient.frame = box?.bounds ?? .zero
            }
        }
        
        // Fix nút Continue
        if let btnGradient = continueButton.layer.sublayers?.first as? CAGradientLayer {
            btnGradient.frame = continueButton.bounds
            btnGradient.cornerRadius = continueButton.frame.height / 2
        }
    }
    
    // MARK: - MVVM Binding
    func bindViewModel() {
        viewModel.onUpdateUI = { [weak self] in
            self?.updateSelectionUI()
        }
    }

    // MARK: - Setup UI Methods
    
    func setupFigmaBackground() {
        // Vẫn dùng code thủ công cho Background chính vì nó là Radial Gradient (Tỏa tròn)
        // Extension applyFigmaGradient mặc định là Linear (Thẳng), nên setup riêng ở đây là chuẩn nhất.
        let gradientLayer = CAGradientLayer()
        gradientLayer.type = .radial
        gradientLayer.colors = [
            UIColor(hex: "#2E145E").cgColor, // ✅ Đã dùng Extension UIColor(hex:)
            UIColor(hex: "#150525").cgColor  // ✅ Đã dùng Extension UIColor(hex:)
        ]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1.5, y: 1.5)
        gradientLayer.frame = view.bounds
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    func setupRowStyles() {
        for row in rowViews {
            // ✅ Dùng Extension hex và withAlphaComponent
            row.backgroundColor = UIColor(hex: "#150525").withAlphaComponent(0.6)
            row.layer.cornerRadius = 16
            row.layer.borderWidth = 1.5
            row.layer.borderColor = UIColor.white.withAlphaComponent(0.1).cgColor
            row.clipsToBounds = true
        }
        
        // Setup Gradient cho 3 hộp Preview
        let previews = [previewBox1, previewBox2, previewBox3]
        for box in previews {
            guard let box = box else { continue }
            
            // ✅ Đã dùng Extension applyFigmaGradient() -> Siêu ngắn gọn!
            let gradient = box.applyFigmaGradient()
            gradient.frame = box.bounds
            gradient.cornerRadius = 8
            
            box.layer.insertSublayer(gradient, at: 0)
            box.layer.cornerRadius = 8
            box.clipsToBounds = true
        }
    }
    
    func setupContinueButton() {
        // ✅ Đã dùng Extension applyFigmaGradient()
        let gradient = continueButton.applyFigmaGradient()
        gradient.frame = continueButton.bounds
        gradient.cornerRadius = continueButton.frame.height / 2
        
        continueButton.layer.insertSublayer(gradient, at: 0)
        
        continueButton.setTitleColor(.white, for: .normal)
        continueButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        continueButton.clipsToBounds = true
        
        // Thêm bóng đổ dùng mã Hex Extension
        continueButton.layer.shadowColor = UIColor(hex: "#DD0B7A").cgColor // ✅ Dùng hex
        continueButton.layer.shadowOpacity = 0.5
        continueButton.layer.shadowRadius = 10
        continueButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        continueButton.layer.masksToBounds = false
    }
    
    func setupGestures() {
        for row in rowViews {
            let tap = UITapGestureRecognizer(target: self, action: #selector(handleRowTap(_:)))
            row.addGestureRecognizer(tap)
            row.isUserInteractionEnabled = true
        }
    }
    
    func setupTitleLabel() {
        // 1. Đổi màu chữ thành TRẮNG
            titleLabel.textColor = .white

            // 2. Tạo hiệu ứng phát sáng (Glow) bằng Shadow
            // Sử dụng màu hồng tím chủ đạo của app để làm màu glow (#DD0B7A)
            // Nếu bạn đã có extension UIColor(hex:), hãy dùng: UIColor(hex: "#DD0B7A").cgColor
            titleLabel.layer.shadowColor = UIColor(red: 0.867, green: 0.043, blue: 0.478, alpha: 1.0).cgColor

            // Offset (0, 0) để quầng sáng tỏa đều ra xung quanh chữ
            titleLabel.layer.shadowOffset = CGSize(width: 0, height: 0)

            // Độ lan của quầng sáng (Tăng giảm số này để glow to hay nhỏ)
            titleLabel.layer.shadowRadius = 10.0

            // Độ đậm của quầng sáng (Từ 0.0 đến 1.0)
            titleLabel.layer.shadowOpacity = 0.8

            // QUAN TRỌNG: Phải set cái này bằng false thì shadow mới hiện ra ngoài phạm vi của label
            titleLabel.layer.masksToBounds = false
            
            // (Tuỳ chọn) Nếu muốn font chữ đậm hơn cho giống Figma
            titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
    }
    
    // MARK: - Actions
    
    @objc func handleRowTap(_ sender: UITapGestureRecognizer) {
        guard let index = sender.view?.tag else { return }
        
        // Gọi ViewModel xử lý logic
        viewModel.selectItem(at: index)
        
        // Hiệu ứng Animation (UI thì để VC lo)
        UIView.animate(withDuration: 0.1, animations: {
            sender.view?.transform = CGAffineTransform(scaleX: 0.98, y: 0.98)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                sender.view?.transform = .identity
            }
        }
    }
    
    @IBAction func radioButtonTapped(_ sender: UIButton) {
        viewModel.selectItem(at: sender.tag)
    }
    
    func updateSelectionUI() {
        for (index, row) in rowViews.enumerated() {
            // Hỏi ViewModel xem dòng này có được chọn không
            let isSelected = viewModel.isRowSelected(at: index)
            
            // ✅ Dùng Extension hex màu hồng chuẩn Figma (#DD0B7A)
            let activeColor = UIColor(hex: "#DD0B7A").cgColor
            let inactiveColor = UIColor.white.withAlphaComponent(0.1).cgColor
            
            // Animation chuyển màu viền cho mượt
            let colorAnimation = CABasicAnimation(keyPath: "borderColor")
            colorAnimation.fromValue = row.layer.borderColor
            colorAnimation.toValue = isSelected ? activeColor : inactiveColor
            colorAnimation.duration = 0.2
            row.layer.add(colorAnimation, forKey: "borderColor")
            row.layer.borderColor = isSelected ? activeColor : inactiveColor
            
            // Cập nhật trạng thái nút Radio
            if index < radioButtons.count {
                radioButtons[index].isSelected = isSelected
            }
        }
    }
    
    // MARK: - Navigation
    
    @IBAction func continueTapped(_ sender: UIButton) {
        let ratio = viewModel.currentRatio
        didSelectRatio?(ratio)
    }
}
