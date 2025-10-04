//
//  SceneDelegate.swift
//  BeReal
//
//  Created by shaun amoah on 9/29/25.
//

import UIKit
import ParseSwift

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        
        guard let _ = (scene as? UIWindowScene) else { return }
        
        // Listen for login notification
        NotificationCenter.default.addObserver(forName: Notification.Name("login"), object: nil, queue: OperationQueue.main) { [weak self] _ in
            self?.login()
        }
        
        // Listen for logout notification
        NotificationCenter.default.addObserver(forName: Notification.Name("logout"), object: nil, queue: OperationQueue.main) { [weak self] _ in
            self?.logOut()
        }
        
        // Check if there is a current user (persisted login)
        if User.current != nil {
            login()
        }
    }
    
    private func login() {
        // Make sure UI updates are done on main thread
        DispatchQueue.main.async { [weak self] in
            
            // Instantiate the storyboard with the main feed
            let storyboard = UIStoryboard(name: Constants.storyboardIdentifier, bundle: nil)
            
            // Instantiate the tab bar controller (or main view controller)
            let viewController = storyboard.instantiateViewController(withIdentifier: Constants.feedNavigationControllerIdentifier)
            
            // Set as root view controller
            self?.window?.rootViewController = viewController
        }
    }
    
    private func logOut() {
        // Logout the Parse user
        User.logout { [weak self] result in
            
            switch result {
            case .success:
                
                // Make sure UI updates are done on main thread
                DispatchQueue.main.async {
                    
                    // Instantiate the storyboard with login screen
                    let storyboard = UIStoryboard(name: Constants.storyboardIdentifier, bundle: nil)
                    
                    // Instantiate the login view controller
                    let viewController = storyboard.instantiateViewController(withIdentifier: Constants.loginNavigationControllerIdentifier)
                    
                    // Set as root view controller
                    self?.window?.rootViewController = viewController
                }
                
            case .failure(let error):
                print("❌ Log out error: \(error)")
            }
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) { }
    func sceneDidBecomeActive(_ scene: UIScene) { }
    func sceneWillResignActive(_ scene: UIScene) { }
    func sceneWillEnterForeground(_ scene: UIScene) { }
    func sceneDidEnterBackground(_ scene: UIScene) { }
}

// Constants for storyboard identifiers
struct Constants {
    static let storyboardIdentifier = "Main"
    static let loginNavigationControllerIdentifier = "LoginNavigationController"
    static let feedNavigationControllerIdentifier = "FeedNavigationController"
}
