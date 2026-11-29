//
//  Lesson03.swift
//  UIKit-GCD
//
//  Created by Edward on 29/11/26.
//

import Synchronization
import UIKit

nonisolated final class UnsafeCounter: @unchecked Sendable {
    var value = 0
}

nonisolated final class QueueCounter: @unchecked Sendable {
    private var value = 0
    private let queue = DispatchQueue(label: "Counter.serial")

    func increment() {
        queue.sync {
            value += 1
        }
    }

    var current: Int {
        queue.sync {
            value
        }
    }
}

nonisolated final class LockCounter: @unchecked Sendable {
    private var value = 0
    private let lock = NSLock()

    func increment() {
        lock.withLock { value += 1 }
    }
    var current: Int {
        lock.withLock { value }
    }
}

// MARK: iOS 18+, Swift's modern lock
nonisolated final class MutextCounter: Sendable {
    private let mutext = Mutex(0)

    func increment() {
        mutext.withLock { $0 += 1 }
    }
    var current: Int { mutext.withLock { $0 } }
}

class Lesson03_RaceVC_SerialVsConcurrent: UIViewController {

    private lazy var statusLabel: UILabel = makeLable(
        "Thread number is on the console"
    )
    private let serialQueue = DispatchQueue(label: "lesson3.serial")
    private let concurrentQueue = DispatchQueue(
        label: "lesson3.concurrent",
        attributes: .concurrent
    )

    override func viewDidLoad() {
        super.viewDidLoad()

        layoutVertically([
            statusLabel,
            makeButton("serialTapped", action: #selector(serialTapped)),
            makeButton("concurrentTapped", action: #selector(concurrentTapped)),
            makeButton("raceTapped", action: #selector(raceTapped)),
            makeButton("queueFixTapped", action: #selector(queueFixTapped)),
            makeButton("lockFixTapped", action: #selector(lockFixTapped)),
            makeButton("mutexFixTapped", action: #selector(mutexFixTapped)),

        ])
    }

    @objc private func serialTapped() {
        print("--- serial: start/end pairs never overlaps")

        for i in 1...4 {
            serialQueue.async {
                log("start \(i)")
                Thread.sleep(forTimeInterval: 0.5)
                log("end \(i)")
            }
        }
    }

    @objc private func concurrentTapped() {
        print("---- concurrent: starts come together, different threads")

        for i in 1...4 {
            concurrentQueue.async {
                log("start \(i)")
                Thread.sleep(forTimeInterval: 0.5)
                log("end \(i)")
            }
        }
    }

    @objc private func raceTapped() {
        print("--- raceTapped: ")

        let counter = UnsafeCounter()
        run(
            name: "⚠️ Unsafe raceTapped",
            increment: { counter.value += 1 },
            result: { counter.value }
        )
    }

    @objc private func queueFixTapped() {
        print("--- queueFixTapped: ")

        let counter = QueueCounter()
        run(
            name: "Serial queue",
            increment: { counter.increment() },
            result: { counter.current }
        )
    }

    @objc private func lockFixTapped() {
        print("--- lockFixTapped")
        let counter = LockCounter()
        run(
            name: "NSLock queue",
            increment: { counter.increment() },
            result: { counter.current }
        )
    }

    @objc private func mutexFixTapped() {
        print("--- mutexFixTapped")

        let counter = MutextCounter()
        run(
            name: "Mutex",
            increment: { counter.increment() },
            result: { counter.current }
        )
    }

    private func run(
        name: String,
        increment: @escaping @Sendable () -> Void,
        result: @escaping @Sendable () -> Int
    ) {
        statusLabel.text = "Running \(name)"

        DispatchQueue.global(qos: .userInitiated).async {
            measure(name) {
                DispatchQueue.concurrentPerform(iterations: 100000) { _ in
                    increment()
                }
            }

            let value = result()
            log("\(name): expected: 100000, got: \(value)")

            DispatchQueue.main.async {
                self.statusLabel.text =
                    "\(name) \n expected 100000 \ngot: \(value)"
            }
        }
    }
}

#Preview {
    Lesson03_RaceVC_SerialVsConcurrent()
}
