//
//   Gọi ViewModel để lưu             self.viewModel.saveDrawing(image: image, name: name)         }                  alert.addAction(cancelAction)         alert.addAction(saveAction)          PreviewViewController.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 20/1/26.
//

import UIKit

class PreviewViewController: UIViewController {
    
    // UI Elements (Bạn nhớ tạo layout bên Storyboard nhé)
    @IBOutlet weak var imageView: UIImageView!
    
    // Dữ liệu được Coordinator truyền vào
    var imageURL: URL!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Hiển thị ảnh
        if let data = try? Data(contentsOf: imageURL) {
            imageView.image = UIImage(data: data)
        }
    }
    
    // --- ACTIONS ---
    
    @IBAction func shareButtonTapped(_ sender: UIButton) {
        guard let image = imageView.image else { return }
        let activityVC = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        present(activityVC, animated: true)
    }
    
    @IBAction func backButtonTapped(_ sender: UIButton) {
        // Quay lại màn hình vẽ (Pop)
        navigationController?.popViewController(animated: true)
    }
    
    
}
