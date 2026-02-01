//
//  StepPreviewViewController.swift
//  NeonBrush
//
//  Created by NeonTeam on 28/1/26.
//

import UIKit
import AVKit // Thư viện video

class StepPreviewViewController: UIViewController {
    
    @IBOutlet weak var videoContainerView: UIView! // Khung chứa video
    @IBOutlet weak var startButton: UIButton!
    
    // Dữ liệu từ màn trước
    var lesson: DrawingLesson?
    
    // Callback báo hiệu cho Coordinator
    var onStartDrawing: ((DrawingLesson) -> Void)?
    
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        playVideo()
    }
    
    // Khi rời màn hình thì dừng video cho đỡ tốn pin
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        player?.pause()
    }
    
    private func setupUI() {
        title = "Preview Video"
        // Trang trí nút Bắt đầu
        startButton.layer.cornerRadius = 25
        startButton.layer.shadowColor = UIColor.systemPink.cgColor
        startButton.layer.shadowOpacity = 0.5
        startButton.layer.shadowOffset = CGSize(width: 0, height: 4)
    }
    
    private func playVideo() {
        guard let lesson = lesson else { return }
        
        // 1. Tìm file video trong Project (Bundle)
        // Lưu ý: File video phải được Add vào Project (Copy items if needed)
        guard let path = Bundle.main.path(forResource: lesson.videoName, ofType: "mp4") else {
            print("⚠️ Không tìm thấy file video: \(lesson.videoName).mp4")
            // Nếu không có video thì hiện tạm màu đen
            videoContainerView.backgroundColor = .black
            return
        }
        
        // 2. Setup Player
        let url = URL(fileURLWithPath: path)
        player = AVPlayer(url: url)
        
        // 3. Tạo Layer hiển thị
        playerLayer = AVPlayerLayer(player: player)
        playerLayer?.videoGravity = .resizeAspect // Giữ đúng tỷ lệ video
        playerLayer?.frame = videoContainerView.bounds
        
        // 4. Thêm vào View
        // (Xoá layer cũ nếu có để tránh chồng chéo)
        videoContainerView.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        videoContainerView.layer.addSublayer(playerLayer!)
        
        // 5. Chạy video (Lặp lại vô tận)
        player?.play()
        
        // Lặp lại video khi chạy hết
        NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: player?.currentItem, queue: .main) { [weak self] _ in
            self?.player?.seek(to: .zero)
            self?.player?.play()
        }
    }
    
    // Cập nhật lại khung hình khi xoay máy
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = videoContainerView.bounds
    }
    
    @IBAction func startButtonTapped(_ sender: UIButton) {
        guard let lesson = lesson else { return }
        // Báo cho Coordinator: "Sếp ơi, khách muốn vẽ bài này!"
        onStartDrawing?(lesson)
    }
    
}
