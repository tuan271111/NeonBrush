//
//  StepDrawingViewController.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 29/1/26.
//

import UIKit

class StepDrawingViewController: UIViewController {
    
    
    @IBOutlet weak var settingsStep: UIButton!
    
    @IBOutlet weak var countStep: UILabel!
    
    
    @IBOutlet weak var undo: UIButton!
    
    
    @IBOutlet weak var redo: UIButton!
    
    
    
    
    
    
    
    var viewModel: StepDrawingViewModel!
    // Closures để báo ngược lại cho Coordinator
    var onBack: (() -> Void)?
    var onSaveSuccess: ((URL) -> Void)?
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // 1. Tắt tính năng vuốt từ mép trái để Back
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
        
        // Hiện lại Navigation Bar cho các màn hình khác (nếu cần)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    private func setupUI() {
        
    }
        
        private func loadLessonData() {
            // Lấy dữ liệu từ ViewModel để hiển thị
            print("🎨 Đang vẽ bài: \(viewModel.lesson.thumbnailName)")
            title = viewModel.lesson.thumbnailName
            
            
        }
    
    
    
}
