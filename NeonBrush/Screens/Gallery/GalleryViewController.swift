//
//  GalleryViewController.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 28/1/26.
//

import UIKit

class GalleryViewController: UIViewController {

    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var emptyLabel: UILabel! // Label thông báo nếu chưa có ảnh
    
    var viewModel = GalleryViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBinding()
        
        // Load dữ liệu mỗi khi màn hình hiện lên
        viewModel.loadData()
    }
    
    // Nếu dùng TabBar hoặc Push, cần reload khi quay lại
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.loadData()
    }
    
    private func setupUI() {
        collectionView.delegate = self
        collectionView.dataSource = self
        
        // Setup Grid Layout (3 cột)
        let layout = UICollectionViewFlowLayout()
        let spacing: CGFloat = 2
        let totalSpacing = spacing * 2 // Trừ lề trái phải
        let width = (UIScreen.main.bounds.width - totalSpacing) / 3
        
        layout.itemSize = CGSize(width: width, height: width) // Ảnh vuông
        layout.minimumInteritemSpacing = spacing
        layout.minimumLineSpacing = spacing
        collectionView.collectionViewLayout = layout
    }
    
    private func setupBinding() {
        viewModel.onDataLoaded = { [weak self] in
            DispatchQueue.main.async {
                self?.collectionView.reloadData()
                // Hiện label trống nếu không có ảnh
                self?.emptyLabel.isHidden = (self?.viewModel.numberOfItems ?? 0) > 0
            }
        }
    }
    
    @IBAction func backButtonTapped(_ sender: UIButton) {
        dismiss(animated: true) // Hoặc popViewController tuỳ luồng
    }
}

// MARK: - CollectionView DataSource & Delegate
extension GalleryViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.numberOfItems
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "GalleryCell", for: indexPath)
        
        // Tìm ImageView theo Tag 100 (Setup trong Storyboard)
        if let imageView = cell.viewWithTag(100) as? UIImageView,
           let item = viewModel.item(at: indexPath.item) {
            imageView.image = item.image
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
        }
        
        return cell
    }
    
    // (Tuỳ chọn) Khi bấm vào ảnh
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // 1. Lấy dữ liệu ảnh tại vị trí click
        guard let item = viewModel.item(at: indexPath.item) else { return }
        
        // 2. Gọi Storyboard (Lưu ý: Tên Storyboard phải đúng là "Main" hoặc "Drawing")
        let storyboard = UIStoryboard(name: "GalleryPreview", bundle: nil)
        
        // 3. Khởi tạo màn hình Preview
        guard let previewVC = storyboard.instantiateViewController(withIdentifier: "GalleryPreviewViewController") as? GalleryPreviewViewController else {
            print("❌ Lỗi: Chưa đặt Storyboard ID 'GalleryPreviewViewController'")
            return
        }
        
        // 4. Inject ViewModel cho màn Preview
        // (Chúng ta tạo VM mới cho nó, chứa đúng cái ảnh vừa bấm)
        let previewViewModel = GalleryPreviewViewModel(item: item)
        previewVC.viewModel = previewViewModel
        
        // 5. Chuyển màn hình
        navigationController?.pushViewController(previewVC, animated: true)
    }
}
