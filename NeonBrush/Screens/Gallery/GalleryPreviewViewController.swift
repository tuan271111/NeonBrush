//
//  GalleryPreviewViewController.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 28/1/26.
//

import UIKit

class GalleryPreviewViewController: UIViewController {

    @IBOutlet weak var imageView: UIImageView!
    
    // Inject ViewModel
    var viewModel: GalleryPreviewViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavigationBar()
        setupBinding() // Lắng nghe kết quả xoá
    }
    
    private func setupUI() {
        view.backgroundColor = .black
        imageView.image = viewModel.item.image
        imageView.contentMode = .scaleAspectFit
    }
    
    private func setupNavigationBar() {
        // Hiện tên ảnh trên thanh tiêu đề (bỏ đuôi .png cho đẹp nếu muốn)
        title = viewModel.item.name
        
        // Nút Share
        let shareBtn = UIBarButtonItem(barButtonSystemItem: .action, target: self, action: #selector(shareTapped))
        
        // Nút Delete (Thùng rác)
        let deleteBtn = UIBarButtonItem(barButtonSystemItem: .trash, target: self, action: #selector(deleteTapped))
        deleteBtn.tintColor = .systemRed
        
        navigationItem.rightBarButtonItems = [deleteBtn, shareBtn]
    }
    
    private func setupBinding() {
        // Lắng nghe khi ViewModel báo "Xoá thành công"
        viewModel.onDeleteSuccess = { [weak self] in
            // Quay về màn hình Gallery
            self?.navigationController?.popViewController(animated: true)
        }
        
        // Lắng nghe khi có lỗi
        viewModel.onError = { [weak self] message in
            let errorAlert = UIAlertController(title: "Lỗi", message: message, preferredStyle: .alert)
            errorAlert.addAction(UIAlertAction(title: "OK", style: .default))
            self?.present(errorAlert, animated: true)
        }
    }
    
    // MARK: - ACTIONS
    
    @objc func shareTapped() {
        let image = viewModel.item.image
        let activityVC = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        
        // Fix crash trên iPad
        if let popover = activityVC.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItems?.last
        }
        
        present(activityVC, animated: true)
    }
    
    @objc func deleteTapped() {
        // 👇 UPDATE THEO Ý BẠN Ở ĐÂY 👇
        let alert = UIAlertController(title: "Xoá tác phẩm này?", message: nil, preferredStyle: .alert)
        
        // Action 1: Huỷ
        let cancelAction = UIAlertAction(title: "Huỷ", style: .cancel, handler: nil)
        
        // Action 2: Xoá ngay (Style destructive để chữ màu đỏ)
        let deleteAction = UIAlertAction(title: "Xoá ngay", style: .destructive) { [weak self] _ in
            // Gọi ViewModel thực hiện xoá
            self?.viewModel.deleteImage()
        }
        
        alert.addAction(cancelAction)
        alert.addAction(deleteAction)
        
        present(alert, animated: true)
    }
}
