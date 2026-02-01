//
//  DrawingViewController+Tools.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 22/1/26.
//

import UIKit

extension DrawingViewController {
    
    // MARK: - UNDO / REDO / CLEAR
    @IBAction func undoButtonTapped(_ sender: UIButton) {
        let result = viewModel.undo(currentImage: userPhotoImageView.image)
        if case .image(let restoredImage) = result.action {
            userPhotoImageView.image = restoredImage
        }
    }
    
    @IBAction func redoButtonTapped(_ sender: UIButton) {
        let result = viewModel.redo(currentImage: userPhotoImageView.image)
        if case .image(let restoredImage) = result.action {
            userPhotoImageView.image = restoredImage
        }
    }
    
    @IBAction func clearButtonTapped(_ sender: UIButton) {
        // Gọi hàm ViewModel
        viewModel.clearCanvas()
        
        // Reset UI (Logic xóa sạch 3 lớp như đã bàn)
        canvasView.strokes = []
        userPhotoImageView.image = nil
        backgroundImageView.image = nil // Nếu muốn xoá cả template
        
        // Xoá khung edit nếu có
        currentResizableView?.removeFromSuperview()
        currentResizableView = nil
        canvasView.isUserInteractionEnabled = true
    }
    
    // MARK: - NAVIGATION & SETTINGS
    @IBAction func backButtonTapped(_ sender: UIButton) {
        showSettingsModal()
    }
    
    func showSettingsModal() {
        let storyboard = UIStoryboard(name: "DrawingSettings", bundle: nil)
        guard let settingsVC = storyboard.instantiateViewController(withIdentifier: "DrawingSettingsViewController") as? DrawingSettingsViewController else { return }
        
        settingsVC.modalPresentationStyle = .overCurrentContext
        settingsVC.modalTransitionStyle = .crossDissolve
        
        settingsVC.onMusicChanged = { _ in }
        settingsVC.onSoundChanged = { _ in }
        settingsVC.onExitRequest = { [weak self] in
            self?.showExitConfirmationDialog()
        }
        
        present(settingsVC, animated: true)
    }
    
    func showExitConfirmationDialog() {
        let storyboard = UIStoryboard(name: "ExitConfirmation", bundle: nil)
        guard let exitVC = storyboard.instantiateViewController(withIdentifier: "ExitConfirmationViewController") as? ExitConfirmationViewController else { return }
        
        exitVC.modalPresentationStyle = .overCurrentContext
        exitVC.modalTransitionStyle = .crossDissolve
        
        exitVC.onStay = { }
        exitVC.onExit = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
        
        present(exitVC, animated: true)
    }
    
    // MARK: - SAVE LOGIC
    @IBAction func saveButtonTapped(_ sender: UIButton) {
        showSaveDialog()
    }
    
    @IBAction func opacitySliderChanged(_ sender: UISlider) {
        let opacity = CGFloat(sender.value)
        backgroundImageView.alpha = opacity
        
    }
    
    func showSaveDialog() {
        let alert = UIAlertController(title: "Lưu tác phẩm", message: nil, preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = "Nhập tên tác phẩm..."
            textField.addTarget(self, action: #selector(self.alertTextFieldDidChange(_:)), for: .editingChanged)
        }
        
        let saveAction = UIAlertAction(title: "Đồng ý", style: .default) { [weak self, weak alert] _ in
            guard let self = self else { return }
            let name = alert?.textFields?.first?.text
            self.performSave(name: name)
        }
        saveAction.isEnabled = false
        
        alert.addAction(UIAlertAction(title: "Huỷ", style: .cancel))
        alert.addAction(saveAction)
        present(alert, animated: true)
    }
    
    @objc func alertTextFieldDidChange(_ sender: UITextField) {
        if let alert = presentedViewController as? UIAlertController,
           let saveAction = alert.actions.last,
           let text = sender.text {
            saveAction.isEnabled = !text.trimmingCharacters(in: .whitespaces).isEmpty
        }
    }
    
    private func performSave(name: String?) {
        guard let finalImage = self.captureFinalImage() else { return }
        
        let drawingName = name ?? "NeonArt_\(Int(Date().timeIntervalSince1970))"
        viewModel.saveDrawing(image: finalImage, name: drawingName)
    }
}
