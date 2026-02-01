//
//  TemplatesViewController.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import UIKit

class TemplatesViewController: UIViewController {
    
    @IBOutlet weak var categorySegment: UISegmentedControl!
    @IBOutlet weak var collectionView: UICollectionView!
    var viewModel: TemplatesViewModel!
    weak var coordinator: AppCoordinator?
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "Category"
        // Setup Grid (2 cột)
        setupCollectionViewLayout()
        // Lắng nghe ViewModel báo load lại data
        viewModel.onReloadData = { [weak self] in
            self?.collectionView.reloadData()
        }
    }
    private func setupCollectionViewLayout() {
        let layout = UICollectionViewFlowLayout()
        let spacing: CGFloat = 10
        let itemWidth = (UIScreen.main.bounds.width - 40) / 2 // Trừ lề 2 bên chia đôi
        
        layout.itemSize = CGSize(width: itemWidth, height: itemWidth * 1.2) // Tỉ lệ ảnh dọc
        layout.sectionInset = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
        layout.minimumInteritemSpacing = spacing
        layout.minimumLineSpacing = spacing
        
        collectionView.collectionViewLayout = layout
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
        
        // Trang trí cell
        cell.layer.cornerRadius = 8
        cell.layer.borderWidth = 1
        cell.layer.borderColor = UIColor.darkGray.cgColor
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // Khi chọn 1 ảnh -> Vào màn hình vẽ
        viewModel.didSelectItem(at: indexPath.row)
    }
}
