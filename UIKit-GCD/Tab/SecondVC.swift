import UIKit

class SecondVC: UIViewController {
    private let queue = DispatchQueue(label: "lesson2.serial")
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        
        layoutVertically([
            makeLable("Predict the print order first,then the console"),
            makeButton("test 1", action: #selector(testOneTapped)),
            makeButton("test 2", action: #selector(runThreadDemo)),
        ])
    }
    
    @objc private func testOneTapped() {
        print("---- async vs sync")
        log("1")
        queue.async {
            log("2 (async)")
        }
        log("3")
        queue.sync {
            log("4 (sync)")
        }
    }
    
    @objc private func runThreadDemo() {
        print("---- which thread?")
        DispatchQueue.global().async {
            log("A: inside global().async")
            
            Thread.sleep(forTimeInterval: 3)
         
            self.queue.async {
                log("B: queue.sync called from a background thread")
            }
            
            DispatchQueue.main.async {
                log("C: back on main")
            }
            
            log("D: after the block")
        }
    }
}

#Preview {
    SecondVC()
}
