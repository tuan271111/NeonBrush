//
//  TemplatesViewController.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import UIKit

class TemplatesViewController: UIViewController {
    
    @IBOutlet weak var categorySegment: UISegmentedControl!
    @IBOutlet weak var categoryScrollView: UIScrollView!
    @IBOutlet weak var collectionView: UICollectionView!
    
    @IBOutlet weak var titleLabel: UILabel!
    
    private let categories = ["All", "Hot trend", "Cartoon", "Anime", "1", "2", "3", "4"]
    private var selectedCategoryIndex = 0
    
    var viewModel: TemplatesViewModel!
    weak var coordinator: AppCoordinator?
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTitleLabel()
        setupCategoryButtons()
        setupCollectionViewLayout()
        setupFigmaBackground()
        // Lắng nghe ViewModel báo load lại data
        viewModel.onReloadData = { [weak self] in
            self?.collectionView.reloadData()
        }
    }
    private func setupCollectionViewLayout() {
        let layout = UICollectionViewFlowLayout()
        let spacing: CGFloat = 10
        let itemWidth = (UIScreen.main.bounds.width - 40) / 2 // Trừ lề 2 bên chia đôi
        
        layout.itemSize = CGSize(width: itemWidth, height: itemWidth) // Hình vuông
        layout.sectionInset = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
        layout.minimumInteritemSpacing = spacing
        layout.minimumLineSpacing = spacing
        
        collectionView.collectionViewLayout = layout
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
    
    private func setupCategoryButtons() {
        categoryScrollView.showsHorizontalScrollIndicator = false
        
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        for (index, category) in categories.enumerated() {
            let button = createCategoryButton(title: category, index: index)
            stackView.addArrangedSubview(button)
        }
        
        categoryScrollView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: categoryScrollView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: categoryScrollView.trailingAnchor, constant: -16),
            stackView.topAnchor.constraint(equalTo: categoryScrollView.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: categoryScrollView.bottomAnchor),
            stackView.heightAnchor.constraint(equalTo: categoryScrollView.heightAnchor)
        ])
    }
    
    private func createCategoryButton(title: String, index: Int) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        button.tag = index
        button.addTarget(self, action: #selector(categoryButtonTapped(_:)), for: .touchUpInside)
        
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 18, bottom: 8, right: 18)
        button.layer.cornerRadius = 18
        button.translatesAutoresizingMaskIntoConstraints = false
        
        // Initial state
        updateButtonAppearance(button, isSelected: index == 0)
        
        return button
    }
    
    private func updateButtonAppearance(_ button: UIButton, isSelected: Bool) {
        if isSelected {
            // Gradient background for selected button (blue to pink)
            button.setTitleColor(.white, for: .normal)
            
            // Add gradient layer
            DispatchQueue.main.async {
                button.layer.sublayers?.removeAll(where: { $0 is CAGradientLayer })
                
                let gradientLayer = CAGradientLayer()
                gradientLayer.frame = button.bounds
                gradientLayer.colors = [
                    UIColor(red: 0.137, green: 0.271, blue: 0.855, alpha: 1.0).cgColor,
                    UIColor(red: 0.867, green: 0.043, blue: 0.478, alpha: 1.0).cgColor   // Magenta/Pink
                ]
                gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
                gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
                gradientLayer.cornerRadius = 18
                button.layer.insertSublayer(gradientLayer, at: 0)
            }
        } else {
            // Gray background with purple/blue text for unselected button
            button.setTitleColor(UIColor(hex: "#6B5FC7"), for: .normal)  // Purple text
            button.backgroundColor = UIColor(hex: "#C0C0C0")  // Gray background
            button.layer.sublayers?.removeAll(where: { $0 is CAGradientLayer })
        }
    }
//    let gradientLayer = CAGradientLayer()
//    gradientLayer.colors = [
//        UIColor(red: 0.137, green: 0.271, blue: 0.855, alpha: 1.0).cgColor,
//        UIColor(red: 0.867, green: 0.043, blue: 0.478, alpha: 1.0).cgColor
//    ]
//    gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
//    gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
//    gradientLayer.frame = saveButton.bounds
//    gradientLayer.cornerRadius = saveButton.frame.height / 2
//    saveButton.layer.insertSublayer(gradientLayer, at: 0)
//    saveButton.clipsToBounds = true
//    saveButton.setTitleColor(.white, for: .normal)
    
    @objc private func categoryButtonTapped(_ sender: UIButton) {
        // Update selected index
        selectedCategoryIndex = sender.tag
        
        // Update all buttons appearance
        if let stackView = categoryScrollView.subviews.first as? UIStackView {
            for view in stackView.arrangedSubviews {
                if let button = view as? UIButton {
                    updateButtonAppearance(button, isSelected: button.tag == selectedCategoryIndex)
                }
            }
        }
        
        // Update collection view data
        viewModel.filterData(categoryIndex: selectedCategoryIndex)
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
    @IBAction func categoryChanged(_ sender: UISegmentedControl) {
        viewModel.filterData(categoryIndex: sender.selectedSegmentIndex)
    }

    @IBAction func newDrawingButtonTapped(_ sender: Any) {
        print("Nút vẽ mới đã được bấm!")
        viewModel.didSelectBaseTemplate()
    }
    
}
// MARK: - Xử lý hiển thị danh sách (DataSource & Delegate)
extension TemplatesViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.numberOfItems()
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TemplateCell", for: indexPath)
        
        // Lấy dữ liệu
        let item = viewModel.item(at: indexPath.row)
        
        // Lấy View thông qua Tag (Mẹo làm nhanh)
        if let imageView = cell.viewWithTag(100) as? UIImageView {
            if let imageFromAssets = UIImage(named: item.imageName) {
                imageView.image = imageFromAssets
                // Nếu ảnh là ảnh màu (Santa, Pumpkin...), bạn KHÔNG cần tintColor
                // Nếu vẫn giữ tintColor, ảnh có thể bị ám màu xanh neon
                imageView.tintColor = .clear
            } else {
                // Fallback: Chỉ hiện icon "photo" nếu quên chưa bỏ ảnh vào Assets
                imageView.image = UIImage(systemName: "photo")
                imageView.tintColor = .lightGray
            }
            
            imageView.contentMode = .scaleAspectFit
        }
        
        // Add gradient neon border to cell
        cell.layer.cornerRadius = 12
        cell.layer.masksToBounds = false
        cell.backgroundColor = .clear
        
        // Add gradient border
        addGradientBorder(to: cell)
        
        // Add neon glow shadow
        cell.layer.shadowColor = UIColor(hex: "#9933FF").cgColor
        cell.layer.shadowRadius = 8
        cell.layer.shadowOpacity = 0.6
        cell.layer.shadowOffset = .zero
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // Khi chọn 1 ảnh -> Vào màn hình vẽ
        viewModel.didSelectItem(at: indexPath.row)
    }
    
    private func addGradientBorder(to cell: UICollectionViewCell) {
        // Remove existing border layers
        cell.layer.sublayers?.removeAll(where: { $0.name == "gradientBorder" })
        
        // Create gradient layer
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = cell.bounds
        gradientLayer.colors = [
            UIColor(hex: "#4D4DFF").cgColor,  // Blue
            UIColor(hex: "#FF00E2").cgColor   // Pink
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.cornerRadius = 12
        
        // Create shape layer for border
        let shapeLayer = CAShapeLayer()
        shapeLayer.lineWidth = 2
        shapeLayer.path = UIBezierPath(roundedRect: cell.bounds, cornerRadius: 12).cgPath
        shapeLayer.fillColor = nil
        shapeLayer.strokeColor = UIColor.white.cgColor
        gradientLayer.mask = shapeLayer
        gradientLayer.name = "gradientBorder"
        
        cell.layer.insertSublayer(gradientLayer, at: 0)
    }
}
