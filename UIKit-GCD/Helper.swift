//
//  Helper.swift
//  UIKit-GCD
//
//  Created by Edward on 27/11/26.
//

import UIKit

func log(_ msg: String) {
    print("[\(Thread.isMainThread ? "Main" : "BG" )] \(msg)")
}

extension UIViewController {
    func makeButton(_ title: String, action: Selector) -> UIButton {
        let button = UIButton(configuration: .filled())
        button.configuration?.title = title
        button.addTarget(self, action: action, for: .touchUpInside)
        
        return button
    }
    
    func makeLable(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textAlignment = .center
        label.numberOfLines = 0
        
        return label
    }
    
    func layoutVertically(_ views: [UIView]) {
        let stack = UIStackView(arrangedSubviews: views)
        
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
    }
}
