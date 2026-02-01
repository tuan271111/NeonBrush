//
//  DrawingViewController+Color.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 22/1/26.
//

import UIKit

// 1. Kế thừa thêm UICollectionViewDelegate & DataSource
extension DrawingViewController: UIColorPickerViewControllerDelegate, UICollectionViewDelegate, UICollectionViewDataSource {
    
    // MARK: - ACTIONS
    @IBAction func colorButtonTapped(_ sender: UIButton) {
        let picker = UIColorPickerViewController()
        picker.selectedColor = viewModel.currentColor
        picker.supportsAlpha = true
        picker.delegate = self
        present(picker, animated: true)
    }
    
    @IBAction func brushButtonTapped(_ sender: UIButton) {
        // A. Tắt cờ Eraser
        viewModel.isEraser = false
        canvasView.isEraser = false
        
        // B. Khôi phục màu vẽ cũ
        canvasView.strokeColor = viewModel.selectedColor
        
        // C. Reset kích thước nét vẽ
        canvasView.strokeWidth = 5.0
        
        // D. Đảm bảo loại cọ là Neon
        canvasView.currentBrushType = .neon
        
        // Hiển thị modal chọn brush mới
        showBrushSelectorModal()
    }
    
    func showBrushSelectorModal() {
        let storyboard = UIStoryboard(name: "BrushSelector", bundle: nil)
        guard let brushVC = storyboard.instantiateViewController(withIdentifier: "BrushSelectorViewController") as? BrushSelectorViewController else { return }
        
        brushVC.modalPresentationStyle = .overCurrentContext
        brushVC.modalTransitionStyle = .crossDissolve
        
        // Truyền brush hiện tại
        brushVC.initialBrush = viewModel.currentBrushType
        brushVC.initialRandomColor = viewModel.isRandomColor
        
        brushVC.onBrushSelected = { [weak self] brushType, isRandomColor in
            guard let self = self else { return }
            self.viewModel.currentBrushType = brushType
            self.viewModel.isRandomColor = isRandomColor
            self.canvasView.currentBrushType = brushType
            self.canvasView.isRandomColor = isRandomColor
        }
        
        brushVC.onCancel = { }
        
        present(brushVC, animated: true)
    }
    

    
    @IBAction func eraserButtonTapped(_ sender: UIButton) {
            // 1. Cập nhật ViewModel (để quản lý trạng thái UI nếu cần)
            viewModel.isEraser = true
            
            // 2. QUAN TRỌNG: Với Canvas, ta KHÔNG dùng chế độ eraser (trong suốt)
            // Mà ta dùng chế độ vẽ thường (normal) nhưng màu ĐEN
            canvasView.isEraser = false
            
            // 3. Cấu hình "Cục tẩy"
            canvasView.strokeColor = .black // Màu đen trùng màu nền
            canvasView.strokeWidth = 10.0          // Nét to để dễ xóa
            canvasView.currentBrushType = .neon    // Loại cọ (chúng ta sẽ tắt glow cho màu đen sau)
    }
    
    
    // MARK: - COLOR PICKER DELEGATE
    func colorPickerViewControllerDidSelectColor(_ viewController: UIColorPickerViewController) {
        updateColorLogic(color: viewController.selectedColor)
    }
    
    func colorPickerViewControllerDidFinish(_ viewController: UIColorPickerViewController) {
        updateColorLogic(color: viewController.selectedColor)
    }
    // Hàm được gọi khi user chọn một màu từ bảng màu
    func didSelectColor(_ color: UIColor) {
        // 1. Cập nhật ViewModel
        viewModel.isEraser = false
        
        // 2. Cấu hình lại Canvas về chế độ vẽ
        canvasView.isEraser = false
        canvasView.strokeColor = color
        
        // 3. Trả lại kích thước nét vẽ bình thường (ví dụ: 5.0)
        canvasView.strokeWidth = 5.0
    }
    // Hàm dùng chung để update màu
    private func updateColorLogic(color: UIColor) {
        // 1. Lưu vào VM
        viewModel.currentColor = color
        
        // 2. Nếu đang tẩy thì tắt tẩy đi
        if viewModel.isEraser {
            viewModel.isEraser = false
            canvasView.isEraser = false
        }
        
        // 3. Cập nhật Canvas
        canvasView.strokeColor = color
        
        // 4. Cập nhật Slider Opacity (để thanh trượt nhảy đúng vị trí alpha của màu mới)
        var white: CGFloat = 0
        var alpha: CGFloat = 0
        color.getWhite(&white, alpha: &alpha)
        opacitySlider.value = Float(alpha)
    }
    
    // MARK: - COLLECTION VIEW DATA SOURCE (Xử lý danh sách cọ)
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return BrushType.allCases.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        // Dequeue Cell với Identifier đã đặt trong Storyboard
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "BrushCell", for: indexPath)
        
        let type = BrushType.allCases[indexPath.item]
        
        // Lấy View theo Tag (Tag 1: Ảnh, Tag 2: Tên)
        let imgView = cell.viewWithTag(1) as? UIImageView
        let label = cell.viewWithTag(2) as? UILabel
        
        // Set dữ liệu
        imgView?.image = UIImage(named: type.iconName) // Đảm bảo Assets đã có ảnh tên ic_brush_neon, v.v.
        label?.text = type.title
        label?.textAlignment = .center
        
        // Highlight (Viền xanh) nếu là cọ đang chọn
        if type == viewModel.currentBrushType {
            cell.layer.borderColor = UIColor.cyan.cgColor // Hoặc màu chủ đạo của App
            cell.layer.borderWidth = 2
            cell.layer.cornerRadius = 8
        } else {
            cell.layer.borderWidth = 0
        }
        
        return cell
    }
    
    // MARK: - COLLECTION VIEW DELEGATE (Xử lý khi chọn)
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let selectedType = BrushType.allCases[indexPath.item]
        
        // 1. Cập nhật ViewModel & Canvas
        viewModel.currentBrushType = selectedType
        canvasView.currentBrushType = selectedType
        
        // 2. Tắt chế độ tẩy (nếu đang bật)
        if viewModel.isEraser {
            viewModel.isEraser = false
            canvasView.isEraser = false
        }
        
        // 3. Reload lại CollectionView để cập nhật cái viền xanh sang ô mới
        collectionView.reloadData()
    }
}
