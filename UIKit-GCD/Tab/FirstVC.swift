import UIKit
import CoreImage.CIFilterBuiltins

// For Example 3
struct User1: Decodable {
    let name: String
    let email: String
    let company: Company

    struct Company: Decodable {
        let name: String
    }
}

class FirstVC: UIViewController {

    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .secondarySystemBackground
        imageView.heightAnchor.constraint(equalToConstant: 180).isActive = true
        return imageView
    }()

    private let progressView = UIProgressView(progressViewStyle: .default)
    private let spinner = UIActivityIndicatorView(style: .medium)
    private lazy var statusLabel = makeLable("Pick an example")

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        layoutVertically([
            imageView,
            progressView,
            spinner,
            statusLabel,
            makeButton("1. Download image", action: #selector(loadImageTapped)),
            makeButton("2. Count primes (progress)", action: #selector(countPrimesTapped)),
            makeButton("3. Fetch JSON (URLSession)", action: #selector(fetchJSONTapped)),
            makeButton("4. Blur the image", action: #selector(blurTapped)),
            makeButton("5. Save big file", action: #selector(saveFileTapped)),
            makeButton("6. ⚠️ The mistake", action: #selector(mistakeTapped)),
        ])
    }

    // MARK: - Example 1: A blocking API → must go to background

    @objc private func loadImageTapped() {
        // On MAIN: prepare the UI
        statusLabel.text = "Downloading image..."
        imageView.image = nil
        spinner.startAnimating()

        DispatchQueue.global(qos: .userInitiated).async {
            // On BG: Data(contentsOf:) BLOCKS until the download finishes
            log("downloading")
            let url = URL(string: "https://picsum.photos/600/400")!
            let data = try? Data(contentsOf: url)
            let image = data.flatMap { UIImage(data: $0) }

            DispatchQueue.main.async {
                // Back on MAIN: show the result
                log("showing image")
                self.spinner.stopAnimating()
                self.imageView.image = image
                self.statusLabel.text = image == nil ? "Failed" : "Image loaded"
            }
        }
    }

    // MARK: - Example 2: Heavy loop + progress updates

    @objc private func countPrimesTapped() {
        statusLabel.text = "Counting primes... (UI still smooth)"
        progressView.progress = 0
        let limit = 2_000_000

        DispatchQueue.global(qos: .userInitiated).async {
            var count = 0

            for n in 2...limit {
                if self.isPrime(n) { count += 1 }

                // Send progress to main sometimes, NOT on every loop (that would flood main)
                if n % 50_000 == 0 {
                    let progress = Float(n) / Float(limit)
                    DispatchQueue.main.async {
                        self.progressView.progress = progress
                    }
                }
            }

            let result = count
            DispatchQueue.main.async {
                self.progressView.progress = 1
                self.statusLabel.text = "Found \(result) primes below \(limit)"
            }
        }
    }

    private func isPrime(_ n: Int) -> Bool {
        if n < 2 { return false }
        if n < 4 { return true }
        if n % 2 == 0 { return false }
        var i = 3
        while i * i <= n {
            if n % i == 0 { return false }
            i += 2
        }
        return true
    }

    // MARK: - Example 3: URLSession is ALREADY in background, only main.async is needed

    @objc private func fetchJSONTapped() {
        statusLabel.text = "Fetching user..."
        spinner.startAnimating()

        let id = Int.random(in: 1...10)
        let url = URL(string: "https://jsonplaceholder.typicode.com/users/\(id)")!

        // ❗️ No DispatchQueue.global() here: URLSession does that for us
        URLSession.shared.dataTask(with: url) { data, _, error in
            log("response arrived")   // prints [BG  ]

            var text = "Failed: \(error?.localizedDescription ?? "unknown error")"
            if let data, let user = try? JSONDecoder().decode(User1.self, from: data) {
                text = "\(user.name)\n\(user.email)\n\(user.company.name)"
            }

            DispatchQueue.main.async {
                self.spinner.stopAnimating()
                self.statusLabel.text = text
            }
        }.resume()
    }

    // MARK: - Example 4: Read UI values on main FIRST, then go to background

    @objc private func blurTapped() {
        // Read imageView.image here on main, NOT inside the background block
        guard let input = imageView.image else {
            statusLabel.text = "Load an image first (Example 1)"
            return
        }

        statusLabel.text = "Blurring..."
        spinner.startAnimating()

        DispatchQueue.global(qos: .userInitiated).async {
            log("blurring")
            let blurred = self.blur(input)

            DispatchQueue.main.async {
                self.spinner.stopAnimating()
                self.imageView.image = blurred
                self.statusLabel.text = "Blurred!"
            }
        }
    }

    private func blur(_ image: UIImage) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }
        let filter = CIFilter.gaussianBlur()
        filter.inputImage = ciImage
        filter.radius = 12
        guard let output = filter.outputImage?.cropped(to: ciImage.extent),
              let cgImage = CIContext().createCGImage(output, from: output.extent)
        else { return nil }
        return UIImage(cgImage: cgImage)
    }

    // MARK: - Example 5: File work → background with .utility QoS

    @objc private func saveFileTapped() {
        statusLabel.text = "Saving..."
        spinner.startAnimating()

        DispatchQueue.global(qos: .utility).async {
            let text = (1...200_000).map { "Line \($0)" }.joined(separator: "\n")
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("big.txt")

            let message: String
            do {
                try text.write(to: url, atomically: true, encoding: .utf8)
                let size = (try? Data(contentsOf: url).count) ?? 0
                message = "Saved \(size / 1024) KB"
            } catch {
                message = "Save failed: \(error.localizedDescription)"
            }
            log(message)

            DispatchQueue.main.async {
                self.spinner.stopAnimating()
                self.statusLabel.text = message
            }
        }
    }

    // MARK: - Example 6: The classic mistake

    @objc private func mistakeTapped() {
        DispatchQueue.global().async {
            Thread.sleep(forTimeInterval: 1)
            self.statusLabel.text = "Updated from background 😱"   // ⚠️ purple warning in Xcode
        }
    }
}

#Preview {
    FirstVC()
}
