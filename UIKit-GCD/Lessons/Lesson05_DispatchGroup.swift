//
//   Lesson05_DispatchGroup.swift
//  UIKit-GCD
//
//  Created by Edward on 30/11/26.
//
import UIKit

class Lesson05_DispatchGroup: UIViewController {
    private lazy var statusLabel = makeLable("Tap a button")
    private let imageViews: [UIImageView] = (0..<3).map { _ in
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .secondarySystemBackground
        imageView.heightAnchor.constraint(equalToConstant: 100).isActive = true
        return imageView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let imageRow = UIStackView(arrangedSubviews: imageViews)
        imageRow.axis = .horizontal
        imageRow.distribution = .fillEqually
        imageRow.spacing = 8

        layoutVertically([
            imageRow,
            statusLabel,
            makeButton("Download 3 images", action: #selector(downloadTapped)),
            makeButton(
                "3 fake tasks (async(group:))",
                action: #selector(fakeTasksTapped)
            ),
        ])
    }

    // MARK: Style 1: enter()/leave(), needed when the work itself is ASYNC (like network calls)
    @objc func downloadTapped() {
        imageViews.forEach { $0.image = nil }
        statusLabel.text = "Downloading..."
        let start = Date()
        let group = DispatchGroup()

        for index in 0..<3 {
            let url = URL(
                string:
                    "https://picsum.photos/300?random=\(Int.random(in: 1...1000))"
            )!

            group.enter()
            URLSession.shared.dataTask(with: url) { data, _, _ in
                let image = data.flatMap { UIImage(data: $0) }
                log("finished image \(index + 1)")

                DispatchQueue.main.async {
                    self.imageViews[index].image = image
                    group.leave()  // ALWAYS leave, even on error
                }
            }.resume()

            group.notify(queue: .main) {
                let time = Date().timeIntervalSince(start)
                log("all images done")
                self.statusLabel.text = String(
                    format: "All 3 images done in %.1fs",
                    time
                )
            }
        }
    }

    // Style 2: async(group:), only works when the work inside the block is SYNCHRONOUS
    @objc func fakeTasksTapped() {
        statusLabel.text = "Running fake tasks..."
        let start = Date()
        let group = DispatchGroup()

        for i in 1...3 {
            DispatchQueue.global().async(group: group) {
                log("task \(i) sleeping \(i)s")
                Thread.sleep(forTimeInterval: Double(i))
                log("task \(i) done")
            }
        }

        group.notify(queue: .main) {
            let time = Date().timeIntervalSince(start)
            self.statusLabel.text = String(
                format: "3 fake tasks done in %.1fs (not 6s!)",
                time
            )
        }
    }
}

#Preview {
    Lesson05_DispatchGroup()
}
