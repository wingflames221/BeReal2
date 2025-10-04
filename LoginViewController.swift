//
//  LoginViewController.swift
//  BeReal
//
//  Created by shaun amoah on 9/29/25.
//

import UIKit
import ParseSwift

class LoginViewController: UIViewController {
    
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    
    @IBAction func onLoginTapped(_ sender: UIButton) {
        // Make sure all fields have text
        guard let username = usernameTextField.text,
              let password = passwordTextField.text,
              !username.isEmpty,
              !password.isEmpty else {
            
            showAlert(description: "Please enter username and password")
            return
        }
        
        // Log in the parse user
        User.login(username: username, password: password) { [weak self] result in
            
            switch result {
            case .success(let user):
                print("✅ Successfully logged in as user: \(user)")
                
                // Post a notification that the user has successfully logged in
                NotificationCenter.default.post(name: Notification.Name("login"), object: nil)
                
            case .failure(let error):
                self?.showAlert(description: error.localizedDescription)
            }
        }
    }
    
    @IBAction func signUpButtonTapped(_ sender: UIButton) {
        performSegue(withIdentifier: "showSignUp", sender: nil)
    }
    
    
    private func showAlert(description: String? = nil) {
        let alertController = UIAlertController(
            title: "Login Error",
            message: description ?? "Unknown error occurred",
            preferredStyle: .alert
        )
        let action = UIAlertAction(title: "OK", style: .default)
        alertController.addAction(action)
        present(alertController, animated: true)
    }
}
