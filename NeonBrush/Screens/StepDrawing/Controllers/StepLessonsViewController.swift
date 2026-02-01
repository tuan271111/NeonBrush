//
//  StepLessonsViewController.swift
//  NeonBrush
//
//  Created by NeonTeam on 28/1/26.
//

import UIKit

class StepLessonsViewController: UIViewController {

    @IBOutlet weak var collectionView: UICollectionView!
    // Dữ liệu được truyền từ màn trước
    var category: DrawingCategory?
    var onLessonSelected: ((DrawingLesson) -> Void)?
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        title = "Các bài vẽ"
        collectionView.delegate = self
        collectionView.dataSource = self
        
        // Layout: List dọc (Mỗi dòng 1 bài) hoặc Grid đều được. Ở đây làm Grid 2 cột giống trên.
        let layout = UICollectionViewFlowLayout()
        let spacing: CGFloat = 16
        let width = (UIScreen.main.bounds.width - (spacing * 3)) / 2
        
        layout.itemSize = CGSize(width: width, height: width * 1.3)
        layout.sectionInset = UIEdgeInsets(top: spacing, left: spacing, bottom: spacing, right: spacing)
        
        collectionView.collectionViewLayout = layout
    }
}

extension StepLessonsViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return category?.lessons.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "LessonCell", for: indexPath)
        
        guard let lesson = category?.lessons[indexPath.item] else { return cell }
        
        // Tag 100: Ảnh Thumbnail
        if let imgView = cell.viewWithTag(100) as? UIImageView {
            imgView.image = UIImage(named: lesson.thumbnailName)
            imgView.layer.cornerRadius = 12
            imgView.clipsToBounds = true
            imgView.contentMode = .scaleAspectFill
        }
        
        // Tag 102: Số bước (Ví dụ: 8 Steps)
        if let stepLbl = cell.viewWithTag(102) as? UILabel {
            stepLbl.text = lesson.stepCountLabel
            stepLbl.numberOfLines = 2             // Cho phép xuống 2 dòng
            stepLbl.textAlignment = .center       // Căn giữa
            stepLbl.adjustsFontSizeToFitWidth = true // Tự co nhỏ chữ nếu cần
            stepLbl.minimumScaleFactor = 0.6      // Co nhỏ tối đa xuống 60%
        }
        // Trang trí Cell cho đẹp (Bóng đổ)
        cell.contentView.layer.cornerRadius = 12
        cell.contentView.layer.masksToBounds = true
        cell.layer.shadowColor = UIColor.black.cgColor
        cell.layer.shadowOffset = CGSize(width: 0, height: 4)
        cell.layer.shadowRadius = 4
        cell.layer.shadowOpacity = 0.2
        cell.layer.masksToBounds = false
        

        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let lesson = category?.lessons[indexPath.item] else { return }
            
            print("👆 User vừa bấm vào bài: \(lesson.title)")
            
            // 👇 GỌI Ở ĐÂY MỚI ĐÚNG
            onLessonSelected?(lesson)    }
}
