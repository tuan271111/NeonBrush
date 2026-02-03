//
//   Gọi ViewModel để lưu             self.viewModel.saveDrawing(image: image, name: name)         }                  alert.addAction(cancelAction)         alert.addAction(saveAction)          PreviewViewController.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 20/1/26.
//

import UIKit

class PreviewViewController: UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    // UI Elements (Bạn nhớ tạo layout bên Storyboard nhé)
    @IBOutlet weak var imageView: UIImageView!
    
    // Dữ liệu được Coordinator truyền vào
    var imageURL: URL!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupFigmaBackground()
        setupTitleLabel()
        // Hiển thị ảnh
        if let data = try? Data(contentsOf: imageURL) {
            imageView.image = UIImage(data: data)
        }
        
    }
    
    // --- ACTIONS ---
    
    @IBAction func backButtonTapped(_ sender: UIButton) {
        print("⬅️ Back button tapped")
        // Quay lại màn hình vẽ (Pop)
        navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func backButtonHomeTapped(_ sender: UIButton) {
    }
    
    @IBAction func shareButtonTapped(_ sender: UIButton) {
        print("📤 Share button tapped")
        guard let image = imageView.image else { return }
        let activityVC = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        present(activityVC, animated: true)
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
    func setupFigmaBackground() {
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
}
