//
//  Helper.swift
//  UIKit-GCD
//
//  Created by Edward on 27/11/26.
//

import UIKit

nonisolated func log(_ msg: String) {
    let thread = Thread.isMainThread ? "Main" : "T\(currentThreadNumber())"
    let queue = String(cString: __dispatch_queue_get_label(nil))
    print("[\(thread) | \(queue)] \(msg)")
}

nonisolated func currentThreadNumber() -> String {
    // "<NSThread: 0x6000...>{number = 7, name = (null)}"
    let text = Thread.current.description
    guard let range = text.range(of: "number = ") else { return "?" }
    return String(text[range.upperBound...].prefix(while: \.isNumber))
}

nonisolated func currentQoS() -> String {
    switch DispatchQoS.QoSClass(rawValue: qos_class_self()) {
    case .userInteractive?: return "userInteractive"
    case .userInitiated?:   return "userInitiated"
    case .default?:         return "default"
    case .utility?:         return "utility"
    case .background?:      return "background"
    default:                return "unspecified"
    }
}

nonisolated func measure(_ title: String, _ block: () -> Void) {
    let start = CFAbsoluteTimeGetCurrent()
    block()
    log("\(title): \(String(format: "%.3f", CFAbsoluteTimeGetCurrent() - start))s")
}

/// Mutable box so @Sendable closures can share a result (protect it yourself!)
nonisolated final class Box<T>: @unchecked Sendable {
    var value: T
    init(_ value: T) { self.value = value }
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
