//
//  ExitConfirmationViewController.swift
//  NeonBrush
//
//  Custom exit confirmation modal theo Figma design
//

import UIKit

class ExitConfirmationViewController: UIViewController {
    
    // MARK: - Callbacks
    var onStay: (() -> Void)?
    var onExit: (() -> Void)?
    
    // MARK: - IBOutlets
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var exitIconImageView: UIImageView!
    @IBOutlet weak var stayButton: UIButton!
    @IBOutlet weak var exitButton: UIButton!
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTapToDismiss()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        // Container bo tròn
        containerView.layer.cornerRadius = 24
        containerView.clipsToBounds = true
        
        // Stay button - white background, purple text, bo tròn
        stayButton.layer.cornerRadius = 24
        stayButton.clipsToBounds = true
        
        // Exit button - gradient background, bo tròn
        exitButton.layer.cornerRadius = 24
        exitButton.clipsToBounds = true
        applyGradientToExitButton()
    }
    
    private func applyGradientToExitButton() {
        // Tạo gradient layer cho nút YES, EXIT
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.6, green: 0.2, blue: 0.8, alpha: 1).cgColor, // Purple
            UIColor(red: 0.9, green: 0.2, blue: 0.5, alpha: 1).cgColor  // Pink
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        gradientLayer.frame = exitButton.bounds
        gradientLayer.cornerRadius = 24
        
        // Insert gradient layer behind title
        exitButton.layer.insertSublayer(gradientLayer, at: 0)
        
        // Lưu lại để update frame khi layout thay đổi
        exitButton.layoutIfNeeded()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // Update gradient frame khi layout thay đổi
        if let gradientLayer = exitButton.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = exitButton.bounds
        }
    }
    
    private func setupTapToDismiss() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped(_:)))
        tapGesture.delegate = self
        view.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    
    @IBAction func closeButtonTapped(_ sender: UIButton) {
        dismiss(animated: true) { [weak self] in
            self?.onStay?()
        }
    }
    
    @IBAction func stayButtonTapped(_ sender: UIButton) {
        dismiss(animated: true) { [weak self] in
            self?.onStay?()
        }
    }
    
    @IBAction func exitButtonTapped(_ sender: UIButton) {
        dismiss(animated: true) { [weak self] in
            self?.onExit?()
        }
    }
    
    @objc private func backgroundTapped(_ gesture: UITapGestureRecognizer) {
        dismiss(animated: true) { [weak self] in
            self?.onStay?()
        }
    }
}

// MARK: - UIGestureRecognizerDelegate

extension ExitConfirmationViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        let location = touch.location(in: view)
        return !containerView.frame.contains(location)
    }
}
