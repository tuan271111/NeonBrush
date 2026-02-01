//
//  DrawingSettingsViewController.swift
//  NeonBrush
//
//  Settings modal với dark theme theo Figma design
//

import UIKit

class DrawingSettingsViewController: UIViewController {

    // MARK: - Callbacks
    var onExitRequest: (() -> Void)?
    var onMusicChanged: ((Bool) -> Void)?
    var onSoundChanged: ((Bool) -> Void)?

    // MARK: - IBOutlets
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var musicToggleButton: UIButton!
    @IBOutlet weak var soundToggleButton: UIButton!
    
    // MARK: - State
    private var isMusicOn: Bool = true
    private var isSoundOn: Bool = true
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTapToDismiss()
        loadSettings()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        // Bo tròn container
        containerView.layer.cornerRadius = 16
        containerView.clipsToBounds = true
    }
    
    private func setupTapToDismiss() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped(_:)))
        tapGesture.delegate = self
        view.addGestureRecognizer(tapGesture)
    }
    
    private func loadSettings() {
        // Load từ UserDefaults
        isMusicOn = UserDefaults.standard.object(forKey: "musicEnabled") as? Bool ?? true
        isSoundOn = UserDefaults.standard.object(forKey: "soundEnabled") as? Bool ?? true
        
        updateToggleImages()
    }
    
    private func updateToggleImages() {
        let musicImage = UIImage(named: isMusicOn ? "toggle_on" : "toggle_off")
        let soundImage = UIImage(named: isSoundOn ? "toggle_on" : "toggle_off")
        
        musicToggleButton.setImage(musicImage, for: .normal)
        soundToggleButton.setImage(soundImage, for: .normal)
    }

    // MARK: - Actions
    
    @IBAction func musicToggleTapped(_ sender: UIButton) {
        isMusicOn.toggle()
        UserDefaults.standard.set(isMusicOn, forKey: "musicEnabled")
        updateToggleImages()
        onMusicChanged?(isMusicOn)
    }
    
    @IBAction func soundToggleTapped(_ sender: UIButton) {
        isSoundOn.toggle()
        UserDefaults.standard.set(isSoundOn, forKey: "soundEnabled")
        updateToggleImages()
        onSoundChanged?(isSoundOn)
    }
    
    @IBAction func exitDrawingButtonTapped(_ sender: UIButton) {
        dismiss(animated: true) { [weak self] in
            self?.onExitRequest?()
        }
    }
    
    @objc private func backgroundTapped(_ gesture: UITapGestureRecognizer) {
        dismiss(animated: true)
    }
}

// MARK: - UIGestureRecognizerDelegate

extension DrawingSettingsViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        // Chỉ dismiss khi tap ngoài containerView
        let location = touch.location(in: view)
        return !containerView.frame.contains(location)
    }
}
