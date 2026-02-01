//
//  StepCategoriesViewController.swift
//  NeonBrush
//
//  Created by NeonTeam on 28/1/26.
//

import UIKit

class StepCategoriesViewController: UIViewController {

    @IBOutlet weak var collectionView: UICollectionView!
    
    // Dữ liệu
    let categories = MockDataService.shared.getCategories()
    var onCategorySelected: ((DrawingCategory) -> Void)?
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        title = "Chủ đề vẽ"
        
        collectionView.delegate = self
        collectionView.dataSource = self
        
        // Setup Grid Layout (2 cột, ảnh to đẹp)
        let layout = UICollectionViewFlowLayout()
        let spacing: CGFloat = 16
        let width = (UIScreen.main.bounds.width - (spacing * 3)) / 2 // (Màn hình - 3 khoảng trống) / 2
        
        layout.itemSize = CGSize(width: width, height: width * 1.2) // Cao hơn rộng chút cho đẹp
        layout.sectionInset = UIEdgeInsets(top: spacing, left: spacing, bottom: spacing, right: spacing)
        layout.minimumLineSpacing = spacing
        
        collectionView.collectionViewLayout = layout
    }
}

extension StepCategoriesViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return categories.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryCell", for: indexPath)
        
        // Lấy dữ liệu
        let category = categories[indexPath.item]
        
        // Setup UI qua Tag (Tag 100: Ảnh, Tag 101: Tên)
        if let imageView = cell.viewWithTag(100) as? UIImageView {
            imageView.image = UIImage(named: category.coverImageName)
            imageView.layer.cornerRadius = 12
            imageView.clipsToBounds = true
            imageView.contentMode = .scaleAspectFill
        }
        
        if let titleLabel = cell.viewWithTag(101) as? UILabel {
            titleLabel.text = category.title
            titleLabel.numberOfLines = 2             // Cho phép xuống 2 dòng
            titleLabel.textAlignment = .center       // Căn giữa
            titleLabel.adjustsFontSizeToFitWidth = true // Tự co nhỏ chữ nếu cần
            titleLabel.minimumScaleFactor = 0.6      // Co nhỏ tối đa xuống 60%
        }
        
        // Trang trí Cell cho đẹp (Bóng đổ)
        cell.contentView.layer.cornerRadius = 12
        cell.contentView.layer.masksToBounds = true
        cell.layer.shadowColor = UIColor.black.cgColor
        cell.layer.shadowOffset = CGSize(width: 0, height: 4)
        cell.layer.shadowRadius = 4
        cell.layer.shadowOpacity = 0.2
        cell.layer.masksToBounds = false
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // 1. Lấy category được chọn
        let selectedCategory = categories[indexPath.item]
        
        // 2. Chuyển sang màn danh sách bài học
        print("View: User chọn danh mục \(selectedCategory.title), xin chỉ đạo!")
        onCategorySelected?(selectedCategory)
    }
}
