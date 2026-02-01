//
//  BrushSelectorViewController.swift
//  NeonBrush
//
//  Modal chọn brush theo Figma design
//

import UIKit

class BrushSelectorViewController: UIViewController {
    
    // MARK: - Callbacks
    var onBrushSelected: ((BrushType, Bool) -> Void)? // (brushType, isRandomColor)
    var onCancel: (() -> Void)?
    
    // MARK: - IBOutlets
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var randomToggleButton: UIButton!
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var okButton: UIButton!
    
    // MARK: - Properties
    private var selectedBrush: BrushType = .neon
    private var isRandomColor: Bool = true
    private let brushTypes: [BrushType] = BrushType.allCases
    
    var initialBrush: BrushType = .neon
    var initialRandomColor: Bool = true
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        selectedBrush = initialBrush
        isRandomColor = initialRandomColor
        setupUI()
        setupTapToDismiss()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // Update gradient frame cho OK button
        if let gradientLayer = okButton.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = okButton.bounds
        }
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        // Container bo tròn góc trên
        containerView.layer.cornerRadius = 24
        containerView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        containerView.clipsToBounds = true
        
        // Cancel button
        cancelButton.layer.cornerRadius = 24
        cancelButton.clipsToBounds = true
        
        // OK button với gradient
        okButton.layer.cornerRadius = 24
        okButton.clipsToBounds = true
        applyGradientToOKButton()
        
        // Collection view
        collectionView.backgroundColor = .clear
        collectionView.allowsMultipleSelection = false
        
        // Update toggle image
        updateRandomToggleImage()
        
        // Select initial brush
        DispatchQueue.main.async {
            if let index = self.brushTypes.firstIndex(of: self.selectedBrush) {
                let indexPath = IndexPath(item: index, section: 0)
                self.collectionView.selectItem(at: indexPath, animated: false, scrollPosition: .centeredVertically)
            }
        }
    }
    
    private func applyGradientToOKButton() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.6, green: 0.2, blue: 0.8, alpha: 1).cgColor,
            UIColor(red: 0.9, green: 0.2, blue: 0.6, alpha: 1).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        gradientLayer.frame = okButton.bounds
        gradientLayer.cornerRadius = 24
        okButton.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func setupTapToDismiss() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped(_:)))
        tapGesture.delegate = self
        view.addGestureRecognizer(tapGesture)
    }
    
    private func updateRandomToggleImage() {
        let image = UIImage(named: isRandomColor ? "toggle_on" : "toggle_off")
        randomToggleButton.setImage(image, for: .normal)
    }
    
    // MARK: - Actions
    
    @IBAction func randomToggleTapped(_ sender: UIButton) {
        isRandomColor.toggle()
        updateRandomToggleImage()
    }
    
    @IBAction func cancelButtonTapped(_ sender: UIButton) {
        dismiss(animated: true) { [weak self] in
            self?.onCancel?()
        }
    }
    
    @IBAction func okButtonTapped(_ sender: UIButton) {
        dismiss(animated: true) { [weak self] in
            guard let self = self else { return }
            self.onBrushSelected?(self.selectedBrush, self.isRandomColor)
        }
    }
    
    @objc private func backgroundTapped(_ gesture: UITapGestureRecognizer) {
        dismiss(animated: true) { [weak self] in
            self?.onCancel?()
        }
    }
}

// MARK: - UICollectionViewDataSource

extension BrushSelectorViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return brushTypes.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "BrushCell", for: indexPath)
        
        let brush = brushTypes[indexPath.item]
        
        // Tìm imageView trong cell
        if let imageView = cell.contentView.subviews.first as? UIImageView {
            imageView.image = UIImage(named: brush.iconName)
        }
        
        // Highlight selected cell
        let isSelected = brush == selectedBrush
        cell.layer.cornerRadius = 12
        cell.layer.borderWidth = isSelected ? 2 : 0
        cell.layer.borderColor = isSelected ? UIColor.cyan.cgColor : UIColor.clear.cgColor
        cell.backgroundColor = isSelected ? UIColor.white.withAlphaComponent(0.1) : .clear
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension BrushSelectorViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedBrush = brushTypes[indexPath.item]
        collectionView.reloadData()
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension BrushSelectorViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // 5 items per row với spacing
        let totalSpacing: CGFloat = 16 + (4 * 8) // padding + spacing giữa các items
        let width = (collectionView.bounds.width - totalSpacing) / 5
        return CGSize(width: width, height: width)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 8
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 16
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
    }
}

// MARK: - UIGestureRecognizerDelegate

extension BrushSelectorViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        let location = touch.location(in: view)
        return !containerView.frame.contains(location)
    }
}
