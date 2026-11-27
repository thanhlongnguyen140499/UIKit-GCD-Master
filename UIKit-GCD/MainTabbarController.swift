//
//  MainTabbarController.swift
//  UIKit-GCD
//
//  Created by Edward on 27/11/26.
//

import UIKit

class MainTabbarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()

        setupTabs()
    }

    private func setupTabs() {
        let firstNav = UINavigationController(rootViewController: FirstVC())
        let secondNav = UINavigationController(rootViewController: SecondVC())
        let thirdNav = UINavigationController(rootViewController: ThirdVC())

        firstNav.tabBarItem = UITabBarItem(
            title: "First",
            image: UIImage(systemName: "house"),
            tag: 0
        )
        secondNav.tabBarItem = UITabBarItem(
            title: "Second",
            image: UIImage(systemName: "bell"),
            tag: 1
        )
        thirdNav.tabBarItem = UITabBarItem(
            title: "star",
            image: UIImage(systemName: "star"),
            tag: 2
        )

        viewControllers = [firstNav, secondNav, thirdNav]
    }
}

#Preview {
    MainTabbarController()
}
