//
//  SymmetricSelectorViewController.swift
//  NeonBrush
//
//  Created by Nguyễn Đăng Quốc Tuấn on 3/2/26.
//

import UIKit

class SymmetricSelectorViewController: UIViewController {
    
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var okButton: UIButton!
    
    var selectedSymmetric: SymmetricType = .none
    var onSymmetricSelected: ((SymmetricType) -> Void)?
    
    private let symmetricTypes: [SymmetricType] = [
        .none, .horizontal, .vertical,
        .diagonal2, .cross, .lines3,
        .lines4, .circular6, .circular12,
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCollectionView()
    }
    
    private func setupUI() {
        // Container with gradient border
        containerView.layer.cornerRadius = 20
        containerView.layer.masksToBounds = true
        containerView.backgroundColor = UIColor(hex: "#0A0820")
        
        // Add gradient border
        addGradientBorder(to: containerView)
        
        // Title
        titleLabel.text = "Select Symmetric"
        titleLabel.textColor = .white
        titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        
        // Cancel button
        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.setTitleColor(.white, for: .normal)
        cancelButton.backgroundColor = UIColor(hex: "#3A3654")
        cancelButton.layer.cornerRadius = 25
        cancelButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        
        // OK button with gradient
        okButton.setTitle("OK", for: .normal)
        okButton.setTitleColor(.white, for: .normal)
        okButton.layer.cornerRadius = 25
        okButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        
        // Add gradient to OK button
        DispatchQueue.main.async {
            self.addGradientBackground(to: self.okButton)
        }
        
        // Dark overlay background
        view.backgroundColor = UIColor.black.withAlphaComponent(0.7)
    }
    
    private func setupCollectionView() {
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = .clear
        
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 12
        layout.minimumLineSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
        
        let itemsPerRow: CGFloat = 3
        let padding = layout.sectionInset.left + layout.sectionInset.right + layout.minimumInteritemSpacing * (itemsPerRow - 1)
        let availableWidth = containerView.frame.width - padding
        let itemWidth = availableWidth / itemsPerRow
        
        layout.itemSize = CGSize(width: itemWidth, height: itemWidth)
        collectionView.collectionViewLayout = layout
    }
    
    private func addGradientBorder(to view: UIView) {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = view.bounds
        gradientLayer.colors = [
            UIColor(hex: "#5E4DFF").cgColor,
            UIColor(hex: "#FF00E2").cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.cornerRadius = 20
        
        let shapeLayer = CAShapeLayer()
        shapeLayer.lineWidth = 2
        shapeLayer.path = UIBezierPath(roundedRect: view.bounds, cornerRadius: 20).cgPath
        shapeLayer.fillColor = nil
        shapeLayer.strokeColor = UIColor.white.cgColor
        gradientLayer.mask = shapeLayer
        
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func addGradientBackground(to button: UIButton) {
        button.layer.sublayers?.removeAll(where: { $0 is CAGradientLayer })
        
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = button.bounds
        gradientLayer.colors = [
            UIColor(hex: "#5E4DFF").cgColor,
            UIColor(hex: "#FF00E2").cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        gradientLayer.cornerRadius = 25
        
        button.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    @IBAction func cancelTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }
    
    @IBAction func okTapped(_ sender: UIButton) {
        onSymmetricSelected?(selectedSymmetric)
        dismiss(animated: true)
    }
}

// MARK: - UICollectionViewDataSource
extension SymmetricSelectorViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return symmetricTypes.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SymmetricCell", for: indexPath)
        let type = symmetricTypes[indexPath.item]
        let isSelected = type == selectedSymmetric
        
        // Find imageView in cell
        if let imageView = cell.contentView.subviews.first as? UIImageView {
            // Map type to icon: ic_shape0 to ic_shape8
            let iconName = "ic_shape\(type.rawValue)"
            imageView.image = UIImage(named: iconName)
            imageView.tintColor = .white
            imageView.contentMode = .scaleAspectFit
        }
        
        // Configure cell appearance
        cell.contentView.layer.cornerRadius = 12
        cell.contentView.layer.masksToBounds = true
        
        if isSelected {
            // Gradient background for selected
            cell.contentView.layer.sublayers?.removeAll(where: { $0 is CAGradientLayer })
            
            let gradientLayer = CAGradientLayer()
            gradientLayer.frame = cell.contentView.bounds
            gradientLayer.colors = [
                UIColor(hex: "#5E4DFF").cgColor,
                UIColor(hex: "#FF00E2").cgColor
            ]
            gradientLayer.startPoint = CGPoint(x: 0, y: 0)
            gradientLayer.endPoint = CGPoint(x: 1, y: 1)
            gradientLayer.cornerRadius = 12
            cell.contentView.layer.insertSublayer(gradientLayer, at: 0)
        } else {
            // Gray background for unselected
            cell.contentView.layer.sublayers?.removeAll(where: { $0 is CAGradientLayer })
            cell.contentView.backgroundColor = UIColor(hex: "#3A3654")
        }
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension SymmetricSelectorViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedSymmetric = symmetricTypes[indexPath.item]
        collectionView.reloadData()
    }
}
