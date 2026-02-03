//
//  AppCoordinator.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 16/1/26.
//

import UIKit
enum DrawingFlowType {
    case freeDraw
    case template
}
class AppCoordinator {
    var window: UIWindow
    var navigationController: UINavigationController
    
    init(window: UIWindow) {
        self.window = window
        self.navigationController = UINavigationController()
    }
    
    func start() {
        // Cấu hình window
        window.rootViewController = navigationController
        window.makeKeyAndVisible()
        
        // Điều hướng vào màn hình Splash đầu tiên
        showSplash()
    }
    
    func showSplash() {
        
        // 1. Tìm file Storyboard tên là "Splash"
        let storyboard = UIStoryboard(name: "Splash", bundle: nil)
        
        // 2. Lấy ViewController có ID là "SplashViewController"
        guard let splashVC = storyboard.instantiateViewController(withIdentifier: "SplashViewController") as? SplashViewController else {
            print("Lỗi: Không tìm thấy SplashViewController trong Storyboard")
            return
        }
        
        // 3. Gán ViewModel (Chuẩn MVVM)
        let viewModel = SplashViewModel()
        splashVC.viewModel = viewModel
        splashVC.coordinator = self // Để Splash có thể gọi ngược lại Coordinator
        
        // 4. Đẩy màn hình vào
        navigationController.pushViewController(splashVC, animated: true)
    }
    // --- 2. Màn Home (Mới thêm) ---
    func showHome() {
        let storyboard = UIStoryboard(name: "Home", bundle: nil)
        // Nhớ đảm bảo ID trong Storyboard là "HomeViewController"
        guard let homeVC = storyboard.instantiateViewController(withIdentifier: "HomeViewController") as? HomeViewController else { return }
        
        let viewModel = HomeViewModel()
        homeVC.viewModel = viewModel
        homeVC.coordinator = self
        
        // Logic: Khi vào Home thì không cho Back lại Splash nữa -> Reset mảng viewControllers
        navigationController.setViewControllers([homeVC], animated: true)
    }
    
    func showGallery() {
        print("Coordinator: Đang chuyển sang màn Gallery...")
        
        // BƯỚC 1: Chuẩn bị "Hậu cần" (Service & ViewModel)
        // Khởi tạo Service để quét ảnh trong folder
        let storageService = StorageService()
        // Khởi tạo ViewModel và đưa Service vào
        let galleryViewModel = GalleryViewModel(storageService: storageService)
        
        // BƯỚC 2: Khởi tạo Giao diện (View)
        // ⚠️ LƯU Ý: Kiểm tra tên Storyboard của bạn là "Main" hay "Drawing"?
        // Nếu bạn làm Gallery chung storyboard với Drawing thì điền "Drawing"
        let storyboard = UIStoryboard(name: "Gallery", bundle: nil)
        
        // Lấy ViewController ra bằng ID "GalleryViewController" mà bạn đã đặt ở bước trước
        guard let galleryVC = storyboard.instantiateViewController(withIdentifier: "GalleryViewController") as? GalleryViewController else {
            print("❌ Lỗi: Không tìm thấy GalleryViewController trong Storyboard")
            return
        }
        
        // BƯỚC 3: Dependency Injection (Gắn não vào xác)
        galleryVC.viewModel = galleryViewModel
        
        // BƯỚC 4: Điều hướng
        // Cách A: Đẩy sang ngang (Push) - Có nút Back tự động
        navigationController.pushViewController(galleryVC, animated: true)
        
        // Cách B: Hiện lên từ dưới (Modal) - Cần nút đóng thủ công
        // navigationController.present(galleryVC, animated: true)
    }
    func showTemplates(ratio: CGFloat) {
        let storyboard = UIStoryboard(name: "Templates", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "TemplatesViewController") as? TemplatesViewController else { return }
        
        let viewModel = TemplatesViewModel()
        
        // LOGIC QUAN TRỌNG:
        // Khi ViewModel báo "Chọn xong rồi" -> Coordinator mới đẩy màn hình Vẽ vào
        viewModel.onSelectTemplate = { [weak self] imageName in
            self?.showDrawing(templateName: imageName, ratio: ratio)
        }
        
        vc.viewModel = viewModel
        vc.coordinator = self
        
        navigationController.pushViewController(vc, animated: true)
    }
    
    func showDrawing(templateName: String?, ratio: CGFloat) {
        // 1. Khởi tạo Service (Tầng thấp nhất)
        let storageService = StorageService()
        // 2. Khởi tạo ViewModel & Inject Service (Tầng giữa)
        let viewModel = DrawingViewModel(storageService: storageService)
        viewModel.initialTemplateName = templateName
        viewModel.canvasRatio = ratio
        viewModel.onNavigateToPreview = { [weak self] url in
            // Gọi hàm chuyển màn hình
            self?.showPreview(url: url)
        }
        let storyboard = UIStoryboard(name: "Drawing", bundle: nil)
        
        guard let drawingVC = storyboard.instantiateViewController(withIdentifier: "DrawingViewController") as? DrawingViewController else {
            print("Lỗi: Không tìm thấy DrawingViewController với ID này")
            return
        }
        
        // 4. INJECTION (Quan trọng nhất): Nhét ViewModel vào ViewController
        drawingVC.viewModel = viewModel
        drawingVC.coordinator = self
        drawingVC.canvasRatio = ratio
        
        // 5. Đẩy màn hình
        print("Coordinator: Đang vào màn vẽ. Template: \(templateName ?? "Trang trắng")")
        navigationController.pushViewController(drawingVC, animated: true)
    }
    // --- HÀM MỚI: HIỂN THỊ MÀN PREVIEW ---
    func showPreview(url: URL) {
        let storyboard = UIStoryboard(name: "Preview", bundle: nil)
        
        // Nhớ đặt ID trong Storyboard là "PreviewViewController"
        guard let previewVC = storyboard.instantiateViewController(withIdentifier: "PreviewViewController") as? PreviewViewController else { return }
        
        // Truyền dữ liệu (Pass Data)
        previewVC.imageURL = url
        
        print("✅ AppCoordinator: Coordinator set to PreviewVC, value: \(self)")
        
        // Push màn hình Preview đè lên màn Drawing
        navigationController.pushViewController(previewVC, animated: true)
    }
    
    // MARK: - Review Video
    func showReviewVideo(videoURL: URL, canvasSize: CGSize, canvasRatio: CGFloat) {
        let storyboard = UIStoryboard(name: "VideoReview", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "ReviewVideoViewController") as? ReviewVideoViewController else {
            print("❌ Cannot find ReviewVideoViewController")
            return
        }
        
        vc.videoURL = videoURL
        vc.canvasSize = canvasSize
        vc.canvasRatio = canvasRatio
        
        navigationController.pushViewController(vc, animated: true)
    }
    
    
    
    //STEP DRAWING
    
    // 1. Hàm hiện danh sách Danh mục
    func showStepCategories() {
        let storyboard = UIStoryboard(name: "StepCategory", bundle: nil) // Hoặc "StepDrawing" nếu bạn tạo file riêng
        guard let vc = storyboard.instantiateViewController(withIdentifier: "StepCategoriesViewController") as? StepCategoriesViewController else { return }
        
        // LẮNG NGHE TÍN HIỆU TỪ VIEW
        vc.onCategorySelected = { [weak self] category in
            // Khi View báo chọn danh mục A -> Coordinator đẩy sang màn Lesson của A
            self?.showStepLessons(category: category)
        }
        
        navigationController.pushViewController(vc, animated: true)
    }

    // 2. Hàm hiện danh sách Bài học
    func showStepLessons(category: DrawingCategory) {
        let storyboard = UIStoryboard(name: "StepLesson", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "StepLessonsViewController") as? StepLessonsViewController else { return }
        
        // BƠM DỮ LIỆU (Injection)
        vc.category = category
        
        // LẮNG NGHE TÍN HIỆU (Chuẩn bị cho bước sau: Vào màn Preview)
        vc.onLessonSelected = { [weak self] lesson in
                    // Khi chọn bài -> Chuyển sang màn Preview
                    self?.showStepPreview(lesson: lesson)
                }
        
        navigationController.pushViewController(vc, animated: true)
    }
    
    //3. Hàm hiện màn hình preview
    func showStepPreview(lesson: DrawingLesson) {
            let storyboard = UIStoryboard(name: "StepPreview", bundle: nil)
            guard let vc = storyboard.instantiateViewController(withIdentifier: "StepPreviewViewController") as? StepPreviewViewController else { return }
            
            // Bơm dữ liệu
            vc.lesson = lesson
            
            // Lắng nghe nút "Bắt đầu vẽ"
            vc.onStartDrawing = { [weak self] lesson in
                print("🚀 Coordinator: Chuyển sang màn hình VẼ (Game Mode)!")
                self?.showStepDrawingGame(lesson: lesson)
            }
            
            navigationController.pushViewController(vc, animated: true)
        }
    func showStepDrawingGame(lesson: DrawingLesson) {
        let storyboard = UIStoryboard(name: "StepDrawing", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "StepDrawingViewController") as? StepDrawingViewController else { return }
        let storageService = StorageService()
        let viewModel = StepDrawingViewModel(lesson: lesson, storageService: storageService)
        vc.viewModel = viewModel
        navigationController.pushViewController(vc, animated: true)
    }
    
    // MARK: - 🚀 FLOW MỚI: CHỌN CANVAS (TỈ LỆ)
        func showChooseCanvas(flowType: DrawingFlowType) {
            // 1. Khởi tạo màn hình Chọn Tỉ lệ
            let storyboard = UIStoryboard(name: "ChooseCanvas", bundle: nil) // Nhớ tạo Storyboard tên này hoặc đổi tên cho đúng
            guard let vc = storyboard.instantiateViewController(withIdentifier: "ChooseCanvasViewController") as? ChooseCanvasViewController else { return }
            
            // 2. Hứng dữ liệu: Khi chọn xong tỉ lệ -> Coordinator quyết định đi đâu
            vc.didSelectRatio = { [weak self] ratio in
                print("3. Coordinator đã nhận được tín hiệu: \(ratio)") // Nếu không hiện dòng này -> Lỗi số 1 (Coordinator chết)
                self?.handleRatioSelection(ratio: ratio, flowType: flowType)
            }
            
            navigationController.pushViewController(vc, animated: true)
        }
        
        // Hàm xử lý logic điều hướng sau khi chọn tỉ lệ
        private func handleRatioSelection(ratio: CGFloat, flowType: DrawingFlowType) {
            switch flowType {
            case .freeDraw:
                // TH1: Vẽ tự do -> Vào thẳng màn vẽ với tỉ lệ đã chọn
                showDrawing(templateName: nil, ratio: ratio)
                
            case .template:
                // TH2: Vẽ theo mẫu -> Vào chọn mẫu, nhưng phải CẦM THEO cái ratio
                showTemplates(ratio: ratio)
            }
        }
    
    // MARK: - Navigation Helper
//    func popToHome() {
//        print("🏠 AppCoordinator: popToHome() called")
//        
//        // Reset navigation stack về màn Home
//        let storyboard = UIStoryboard(name: "Home", bundle: nil)
//        guard let homeVC = storyboard.instantiateViewController(withIdentifier: "HomeViewController") as? HomeViewController else {
//            print("❌ ERROR: Cannot find HomeViewController in storyboard")
//            return
//        }
//        
//        let viewModel = HomeViewModel()
//        homeVC.viewModel = viewModel
//        homeVC.coordinator = self
//        
//        print("✅ AppCoordinator: Setting HomeVC as root")
//        
//        // Set lại navigation stack với HomeVC là root
//        navigationController.setViewControllers([homeVC], animated: true)
//    }
}
