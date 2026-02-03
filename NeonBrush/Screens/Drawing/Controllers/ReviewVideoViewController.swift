//
//  ReviewVideoViewController.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 3/2/26.
//

import UIKit
import AVFoundation
import Photos

class ReviewVideoViewController: UIViewController {
    
    @IBOutlet weak var playPauseButton: UIButton!
    @IBOutlet weak var downloadButton: UIButton!
    
    var videoURL: URL!
    var canvasSize: CGSize = CGSize(width: 300, height: 300)
    var canvasRatio: CGFloat = 1.0
    
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private var videoContainerView: UIView!
    private var isPlaying = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupVideoContainer() // Setup container TRƯỚC khi add gradient
        setupFigmaBackground()
        setupVideoPlayer()
        
        // Đưa buttons lên trên cùng
        if let playBtn = playPauseButton {
            view.bringSubviewToFront(playBtn)
        }
        if let downBtn = downloadButton {
            view.bringSubviewToFront(downBtn)
        }
        
        print("🎬 ReviewVideoViewController loaded")
        print("📹 Video URL: \(videoURL?.absoluteString ?? "nil")")
        print("📐 Canvas ratio: \(canvasRatio)")
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // Update gradient background
        if let gradient = view.layer.sublayers?.first as? CAGradientLayer {
            gradient.frame = view.bounds
        }
        
        // Update video container frame
        updateVideoContainerFrame()
    }
    
    func setupFigmaBackground() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.type = .radial
        gradientLayer.colors = [
            UIColor(hex: "#2E145E").cgColor,
            UIColor(hex: "#150525").cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1.5, y: 1.5)
        gradientLayer.frame = view.bounds
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func setupVideoContainer() {
        // Tạo UIView để chứa video player
        videoContainerView = UIView()
        videoContainerView.backgroundColor = UIColor.black
        videoContainerView.layer.cornerRadius = 20
        videoContainerView.clipsToBounds = true
        
        // Thêm gradient border rõ ràng
        videoContainerView.layer.borderWidth = 3
        videoContainerView.layer.borderColor = UIColor(hex: "#FF00E2").cgColor
        
        view.addSubview(videoContainerView)
        
        print("✅ Video container created and added to view")
    }
    
    private func updateVideoContainerFrame() {
        guard videoContainerView != nil else { return }
        
        let screenWidth = view.bounds.width
        let screenHeight = view.bounds.height
        let safeTop: CGFloat = view.safeAreaInsets.top + 100 // Dưới buttons
        
        var videoWidth: CGFloat
        var videoHeight: CGFloat
        
        // Tính size dựa trên ratio
        let maxWidth = screenWidth - 40 // padding 20 mỗi bên
        let maxHeight = screenHeight - safeTop - 100 // padding bottom
        
        if canvasRatio >= 1.0 {
            // Landscape hoặc Square
            videoWidth = min(maxWidth, maxHeight * canvasRatio)
            videoHeight = videoWidth / canvasRatio
        } else {
            // Portrait
            videoHeight = min(maxHeight, maxWidth / canvasRatio)
            videoWidth = videoHeight * canvasRatio
        }
        
        // Đảm bảo không vượt quá giới hạn
        if videoWidth > maxWidth {
            videoWidth = maxWidth
            videoHeight = videoWidth / canvasRatio
        }
        if videoHeight > maxHeight {
            videoHeight = maxHeight
            videoWidth = videoHeight * canvasRatio
        }
        
        // Center horizontally, đặt dưới buttons
        let x = (screenWidth - videoWidth) / 2
        let y = safeTop + (maxHeight - videoHeight) / 2
        
        videoContainerView.frame = CGRect(x: x, y: y, width: videoWidth, height: videoHeight)
        
        // Update player layer frame
        playerLayer?.frame = videoContainerView.bounds
        
        print("📐 Video container frame: \(videoContainerView.frame)")
    }
    
    private func setupVideoPlayer() {
        guard let videoURL = videoURL else {
            print("❌ No video URL provided")
            return
        }
        
        // Kiểm tra file tồn tại
        if !FileManager.default.fileExists(atPath: videoURL.path) {
            print("❌ Video file not found: \(videoURL.path)")
            return
        }
        
        print("✅ Video file exists at: \(videoURL.path)")
        
        // Tạo AVPlayerItem để kiểm tra trạng thái
        let playerItem = AVPlayerItem(url: videoURL)
        
        // Create player
        player = AVPlayer(playerItem: playerItem)
        playerLayer = AVPlayerLayer(player: player)
        playerLayer?.videoGravity = .resizeAspect
        playerLayer?.backgroundColor = UIColor.clear.cgColor
        
        // Add player layer vào video container
        if let playerLayer = playerLayer {
            videoContainerView.layer.addSublayer(playerLayer)
            playerLayer.frame = videoContainerView.bounds
        }
        
        // Observer để biết khi video sẵn sàng
        playerItem.addObserver(self, forKeyPath: "status", options: [.new], context: nil)
        
        // Add observer for video end
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(videoDidEnd),
            name: .AVPlayerItemDidPlayToEndTime,
            object: player?.currentItem
        )
        
        print("✅ Video player setup complete")
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "status" {
            if let playerItem = object as? AVPlayerItem {
                switch playerItem.status {
                case .readyToPlay:
                    print("✅ Video ready to play!")
                case .failed:
                    print("❌ Video failed: \(playerItem.error?.localizedDescription ?? "Unknown")")
                case .unknown:
                    print("⏳ Video status unknown")
                @unknown default:
                    break
                }
            }
        }
    }
    
    // MARK: - IBActions
    @IBAction func playPauseButtonTapped(_ sender: UIButton) {
        print("▶️ Play/Pause button tapped!")
        
        guard let player = player else {
            print("❌ Player is nil")
            return
        }
        
        if isPlaying {
            print("⏸ Pausing video")
            player.pause()
            playPauseButton.isSelected = false
            isPlaying = false
        } else {
            print("▶️ Playing video")
            player.play()
            playPauseButton.isSelected = true
            isPlaying = true
        }
    }
    
    @IBAction func downloadButtonTapped(_ sender: UIButton) {
        print("💾 Download button tapped!")
        
        guard let videoURL = videoURL else {
            print("❌ Video URL is nil")
            showAlert(title: "Error", message: "No video to download")
            return
        }
        
        // Kiểm tra file tồn tại
        if !FileManager.default.fileExists(atPath: videoURL.path) {
            print("❌ Video file does not exist at: \(videoURL.path)")
            showAlert(title: "Error", message: "Video file not found")
            return
        }
        
        // Request permission
        PHPhotoLibrary.requestAuthorization { [weak self] status in
            DispatchQueue.main.async {
                switch status {
                case .authorized, .limited:
                    self?.saveVideoToPhotos(videoURL)
                case .denied, .restricted:
                    self?.showAlert(title: "Permission Denied", message: "Please allow access to Photos in Settings")
                default:
                    break
                }
            }
        }
    }
    
    private func saveVideoToPhotos(_ videoURL: URL) {
        print("💾 Saving video to Photos: \(videoURL.path)")
        
        PHPhotoLibrary.shared().performChanges({
            PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: videoURL)
        }) { [weak self] success, error in
            DispatchQueue.main.async {
                if success {
                    print("✅ Video saved!")
                    self?.showAlert(title: "Success", message: "Video saved to Photos!")
                } else {
                    print("❌ Failed: \(error?.localizedDescription ?? "Unknown")")
                    self?.showAlert(title: "Error", message: error?.localizedDescription ?? "Failed to save")
                }
            }
        }
    }
    
    @objc private func videoDidEnd() {
        print("🏁 Video ended")
        player?.seek(to: .zero)
        playPauseButton.isSelected = false
        isPlaying = false
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    deinit {
        player?.currentItem?.removeObserver(self, forKeyPath: "status")
        NotificationCenter.default.removeObserver(self)
        player?.pause()
        player = nil
    }
}
