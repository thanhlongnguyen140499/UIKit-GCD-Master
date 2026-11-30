import UIKit

class ThirdVC: UITableViewController {

    private let lessons: [(title: String, make: () -> UIViewController)] = [
        ("3. Serial vs Concurrent", { Lesson03_RaceVC_SerialVsConcurrent() }),
        (
            "4. asyncAfter vs DispatchWorkItem (debounce and cancel)",
            {
                Lesson04_DebounceAndCancel()
            }
        ),
        (
            "5. DispatchGroup",
            {
                Lesson05_DispatchGroup()
            }
        ),
        (
            "6. DashboardViewController",
            {
                DashboardViewController()
            }
        ),
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "GCD lessons"
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
    }

    override func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        lessons.count
    }

    override func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: "Cell",
            for: indexPath
        )
        var config = cell.defaultContentConfiguration()
        config.text = lessons[indexPath.row].title
        cell.contentConfiguration = config
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    override func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        let vc = lessons[indexPath.row].make()
        vc.title = lessons[indexPath.row].title
        navigationController?.pushViewController(vc, animated: true)
    }
}

#Preview {
    ThirdVC()
}
