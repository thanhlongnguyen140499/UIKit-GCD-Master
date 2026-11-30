//
//  Lesson04_DebounceAndCancel.swift
//  UIKit-GCD
//
//  Created by Edward on 30/11/26.
//

import UIKit

class Lesson04_DebounceAndCancel: UIViewController {

    private let textField = UITextField()
    private lazy var resultLabel = makeLable("Type quickly in the search field")

    private var searchWorkItem: DispatchWorkItem?
    private var delayedAlertItem: DispatchWorkItem?
    private var searchCount = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        textField.borderStyle = .roundedRect
        textField.placeholder = "Search..."
        textField.autocorrectionType = .no
        textField.addTarget(
            self,
            action: #selector(textChanged),
            for: .editingChanged
        )

        layoutVertically([
            textField,
            resultLabel,
            makeButton(
                "Show alert in 3 seconds",
                action: #selector(scheduleAlertTapped)
            ),
            makeButton(
                "Cancel the alert",
                action: #selector(cancelAlertTapped)
            ),
        ])
    }

    @objc func textChanged() {
        searchWorkItem?.cancel()

        let text = textField.text ?? ""
        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }

            self.searchCount += 1
            log("searching for '\(text)'")
            self.resultLabel.text = "Search #\(self.searchCount): \(text)"
        }

        searchWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: workItem)
    }

    @objc func scheduleAlertTapped() {
        delayedAlertItem?.cancel()

        let workItem = DispatchWorkItem { [weak self] in
            let alert = UIAlertController(
                title: "⏰",
                message: "3 seconds passed",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self?.present(alert, animated: true)
        }

        delayedAlertItem = workItem
        resultLabel.text = "Alert scheduled..."
        DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: workItem)
    }

    @objc func cancelAlertTapped() {
        delayedAlertItem?.cancel()
        resultLabel.text = "Alert cancelled"
    }
}

#Preview {
    Lesson04_DebounceAndCancel()
}
