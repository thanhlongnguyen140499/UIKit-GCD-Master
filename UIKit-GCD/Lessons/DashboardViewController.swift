import UIKit

// MARK: - Models

struct User { let name: String }
struct Post { let title: String }
enum APIError: Error { case serverDown }

// MARK: - Fake API (completion handlers, called on background threads like real APIs)

final class FakeAPI {
    func fetchUser(completion: @escaping (Result<User, Error>) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 1.0) {
            completion(.success(User(name: "Taylor")))
        }
    }

    func fetchPosts(completion: @escaping (Result<[Post], Error>) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 2.0) {
            completion(
                .success([
                    Post(title: "GCD basics"),
                    Post(title: "DispatchGroup tips"),
                ])
            )
        }
    }

    func fetchUnreadCount(completion: @escaping (Result<Int, Error>) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 1.5) {
            completion(.failure(APIError.serverDown))  // simulate a failure
        }
    }
}

// MARK: - View Controller

final class DashboardViewController: UIViewController {

    private let api = FakeAPI()
    private let label = UILabel()
    private let spinner = UIActivityIndicatorView(style: .large)
    private let reloadButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        loadDashboard()
    }

    @objc private func loadDashboard() {
        spinner.startAnimating()
        reloadButton.isEnabled = false
        label.text = "Loading…"

        let group = DispatchGroup()
        let lock = NSLock()  // completions arrive on different threads
        var user: User?
        var posts: [Post] = []
        var unreadCount: Int?
        var errors: [Error] = []
        let start = Date()

        // 1) User — enter BEFORE starting the work
        group.enter()
        api.fetchUser { result in
            defer { group.leave() }  // runs on every path, success or failure
            lock.lock()
            defer { lock.unlock() }
            switch result {
            case .success(let value): user = value
            case .failure(let error): errors.append(error)
            }
        }

        // 2) Posts
        group.enter()
        api.fetchPosts { result in
            defer { group.leave() }
            lock.lock()
            defer { lock.unlock() }
            switch result {
            case .success(let value): posts = value
            case .failure(let error): errors.append(error)
            }
        }

        // 3) Unread count (this one fails)
        group.enter()
        api.fetchUnreadCount { result in
            defer { group.leave() }
            lock.lock()
            defer { lock.unlock() }
            switch result {
            case .success(let value): unreadCount = value
            case .failure(let error): errors.append(error)
            }
        }

        // Fires once, after all three leave() calls — on the main queue, so UI work is safe
        group.notify(queue: .main) { [weak self] in
            guard let self else { return }
            self.spinner.stopAnimating()
            self.reloadButton.isEnabled = true

            let elapsed = Date().timeIntervalSince(start)
            var lines = [
                "Welcome, \(user?.name ?? "unknown")",
                "Posts: \(posts.map(\.title).joined(separator: ", "))",
                "Unread: \(unreadCount.map(String.init) ?? "unavailable")",
            ]
            if !errors.isEmpty {
                lines.append("⚠️ \(errors.count) request(s) failed")
            }
            lines.append(
                String(
                    format:
                        "Finished in %.1fs (not 4.5s, they ran in parallel)",
                    elapsed
                )
            )
            self.label.text = lines.joined(separator: "\n\n")
        }
    }

    private func setupUI() {
        label.numberOfLines = 0
        label.textAlignment = .center
        reloadButton.setTitle("Reload", for: .normal)
        reloadButton.addTarget(
            self,
            action: #selector(loadDashboard),
            for: .touchUpInside
        )

        let stack = UIStackView(arrangedSubviews: [
            spinner, label, reloadButton,
        ])
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(
                equalTo: view.layoutMarginsGuide.leadingAnchor
            ),
            stack.trailingAnchor.constraint(
                equalTo: view.layoutMarginsGuide.trailingAnchor
            ),
        ])
    }
}

#Preview {
    DashboardViewController()
}
