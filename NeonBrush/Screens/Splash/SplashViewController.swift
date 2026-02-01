//
//  SplashViewController.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import UIKit

class SplashViewController: UIViewController {
    var viewModel: SplashViewModel!
    weak var coordinator: AppCoordinator?
    override func viewDidLoad() {
        super.viewDidLoad()
        print("Splash Screen đã lên sóng!")
        
        // Demo: Tự động chuyển sang Home sau 2 giây
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.coordinator?.showHome()
            print("Đáng lẽ chuyển sang Home ở đây")
        }
        
    }
}
