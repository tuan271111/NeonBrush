//
//  HomeViewController.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import UIKit

class HomeViewController: UIViewController {
    
    @IBOutlet weak var neonTitleLabel: UILabel!
    @IBOutlet weak var templatesCollectionView: UICollectionView!
    
    var viewModel: HomeViewModel!
    weak var coordinator: AppCoordinator?
    
    // Templates data
    private let templates = ["cat", "dog", "ghost", "pumpkin", "santa", "xmas_tree"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupNeonTitle()
        setupCollectionView()
        
        // LẮNG NGHE LỆNH TỪ VIEWMODEL
        viewModel.onNavigate = { [weak self] navigation in
            switch navigation {
            
            // TH1: Vẽ tự do -> Gọi Coordinator mở màn chọn Canvas kèm vé Free
            case .freeDraw:
                self?.coordinator?.showChooseCanvas(flowType: .freeDraw)
                
            // TH2: Vẽ theo mẫu -> Gọi Coordinator mở màn chọn Canvas kèm vé Template
            case .templateDraw:
                self?.coordinator?.showChooseCanvas(flowType: .template)
                
            case .stepByStep:
                self?.coordinator?.showStepCategories()
                
            case .gallery:
                self?.coordinator?.showGallery()
            }
        }
    }
    
    private func setupNeonTitle() {
        // Set text with white color
        neonTitleLabel.textColor = .white
        neonTitleLabel.backgroundColor = .clear
        
        // Create strong pink/magenta neon glow effect (no border, just glow)
        neonTitleLabel.layer.shadowColor = UIColor(hex: "#FF00E2").cgColor
        neonTitleLabel.layer.shadowRadius = 15
        neonTitleLabel.layer.shadowOpacity = 1.0
        neonTitleLabel.layer.shadowOffset = .zero
        neonTitleLabel.layer.masksToBounds = false
    }
    
    private func setupCollectionView() {
        templatesCollectionView.dataSource = self
        templatesCollectionView.delegate = self
        templatesCollectionView.showsVerticalScrollIndicator = true
        templatesCollectionView.bounces = false // Prevent over-scrolling
        templatesCollectionView.clipsToBounds = true
        templatesCollectionView.backgroundColor = .clear
    }
    
    // MARK: - Actions
    
    // Nút này hiện tại bạn đang đặt tên là "Freestyle" (Vẽ tự do)
    @IBAction func freestyleButtonTapped(_ sender: Any) {
        // Cách 1: Nếu nút này chỉ dành cho Vẽ Tự Do
         viewModel.didTapFreestyle()
    
    }
    
    // Nếu bạn đã thêm một nút "Template" riêng trong Storyboard thì nối vào đây
    @IBAction func templateButtonTapped(_ sender: Any) {
        viewModel.didTapTemplate()
    }
    
    @IBAction func stepButtonTapped(_ sender: Any) {
        viewModel.didTapStepByStep()
    }
    
    @IBAction func galleryButtonTapped(_ sender: Any) {
        viewModel.didTapGallery()
    }
}

// MARK: - UICollectionViewDataSource
extension HomeViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return templates.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TemplateCell", for: indexPath)
        
        // Find imageView in cell
        if let imageView = cell.contentView.subviews.first as? UIImageView {
            let imageName = templates[indexPath.item]
            imageView.image = UIImage(named: imageName)
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            imageView.layer.cornerRadius = 8
        }
        
        // Setup contentView
        cell.contentView.layer.cornerRadius = 8
        cell.contentView.layer.masksToBounds = true
        cell.contentView.backgroundColor = .clear
        
        // Apply purple neon border + glow to cell
        cell.layer.cornerRadius = 8
        cell.layer.masksToBounds = false
        cell.backgroundColor = .clear
        
        // Add purple border
        cell.layer.borderWidth = 2
        cell.layer.borderColor = UIColor(red: 0.6, green: 0.3, blue: 1.0, alpha: 1.0).cgColor
        
        // Add neon glow shadow
        cell.layer.shadowColor = UIColor(red: 0.6, green: 0.3, blue: 1.0, alpha: 1.0).cgColor
        cell.layer.shadowRadius = 12
        cell.layer.shadowOpacity = 0.9
        cell.layer.shadowOffset = .zero
        
        // Force shadow rendering
        cell.layer.shouldRasterize = true
        cell.layer.rasterizationScale = UIScreen.main.scale
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension HomeViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // Khi tap vào template -> chuyển sang màn Template Drawing
        viewModel.didTapTemplate()
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension HomeViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let spacing: CGFloat = 12 // spacing between items
        let availableWidth = collectionView.bounds.width - spacing
        let itemWidth = floor(availableWidth / 2)
        return CGSize(width: itemWidth, height: itemWidth)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
    }
}
