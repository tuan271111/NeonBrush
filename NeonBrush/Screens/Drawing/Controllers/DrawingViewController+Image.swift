//
//  DrawingViewController+Image.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 22/1/26.
//

import UIKit
import PhotosUI

extension DrawingViewController: PHPickerViewControllerDelegate {
    
    // MARK: - ACTIONS
    @IBAction func importImageButtonTapped(_ sender: UIButton) {
        finalizeCurrentResizableImage() // Chốt ảnh cũ trước
        
        var config = PHPickerConfiguration()
        config.selectionLimit = 1
        config.filter = .images
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        present(picker, animated: true)
    }
    
    // MARK: - IMAGE LOGIC
    func addImageToEdit(image: UIImage) {
        let size = CGSize(width: 250, height: 250)
        let frame = CGRect(x: view.bounds.midX - 125, y: view.bounds.midY - 125, width: 250, height: 250)
        
        let resizableView = ResizableContainerView(image: image, frame: frame)
        
        // Layering: Dưới Canvas, Trên UserPhoto
        canvasView.superview?.insertSubview(resizableView, belowSubview: canvasView)
        
        currentResizableView = resizableView
        canvasView.isUserInteractionEnabled = false // Tắt vẽ để chỉnh ảnh
    }

    
    func finalizeCurrentResizableImage() {
        guard let resizableView = currentResizableView else { return }
        
        let oldImage = userPhotoImageView.image
        let stickerImage = resizableView.renderToImage()
        mergeImageToUserLayer(sticker: stickerImage, frame: resizableView.frame)
        
        viewModel.trackImageChange(oldImage: oldImage, newImage: userPhotoImageView.image)
        
        resizableView.removeFromSuperview()
        currentResizableView = nil
        canvasView.isUserInteractionEnabled = true // Bật lại vẽ
    }

    private func mergeImageToUserLayer(sticker: UIImage, frame: CGRect) {
        let renderer = UIGraphicsImageRenderer(bounds: canvasView.bounds)
        let combinedImage = renderer.image { context in
            userPhotoImageView.image?.draw(in: canvasView.bounds)
            sticker.draw(in: frame)
        }
        userPhotoImageView.image = combinedImage
    }
    
    // MARK: - PHPICKER DELEGATE
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let provider = results.first?.itemProvider,
              provider.canLoadObject(ofClass: UIImage.self) else { return }
        
        provider.loadObject(ofClass: UIImage.self) { [weak self] image, _ in
            DispatchQueue.main.async {
                if let uiImage = image as? UIImage {
                    self?.addImageToEdit(image: uiImage)
                }
            }
        }
    }
    
    func captureFinalImage() -> UIImage? {
            // 1. Lưu trạng thái cũ
            let savedZoomScale = scrollView.zoomScale
            let savedContentOffset = scrollView.contentOffset
            
            // 2. Reset về 1.0 (Bắt buộc để không bị lệch nét vẽ)
            UIView.performWithoutAnimation {
                scrollView.zoomScale = 1.0
                containerView.layoutIfNeeded()
            }
            
            // 3. Cấu hình chụp ảnh (Scale 0.0 để lấy độ nét cao nhất của màn hình)
            let format = UIGraphicsImageRendererFormat()
            format.scale = 0.0
            
            // 4. Chụp lại toàn bộ nội dung trong containerView
            let renderer = UIGraphicsImageRenderer(bounds: containerView.bounds, format: format)
            
            let image = renderer.image { context in
                // Dùng drawHierarchy để render chính xác cả View con và Layer
                containerView.drawHierarchy(in: containerView.bounds, afterScreenUpdates: true)
            }
            
            // 5. Trả lại trạng thái cũ cho người dùng
            UIView.performWithoutAnimation {
                scrollView.zoomScale = savedZoomScale
                scrollView.setContentOffset(savedContentOffset, animated: false)
            }
            
            return image
        }
}
