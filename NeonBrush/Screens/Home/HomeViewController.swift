//
//  HomeViewController.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import UIKit

class HomeViewController: UIViewController {
    
    var viewModel: HomeViewModel!
    weak var coordinator: AppCoordinator?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Neon Brush"
        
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
