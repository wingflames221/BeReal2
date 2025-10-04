//
//  SignUpView.swift
//  BeReal
//
//  Created by shaun amoah on 9/29/25.
//

import UIKit
import ParseSwift

class SignUpViewController: UIViewController {
    
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    @IBAction func onSignUpTapped(_ sender: UIButton) {
        // Make sure all fields have text
        guard let username = usernameTextField.text,
              let email = emailTextField.text,
              let password = passwordTextField.text,
              !username.isEmpty,
              !email.isEmpty,
              !password.isEmpty else {
            
            showAlert(description: "Please fill in all fields")
            return
        }
        
        // Create new user
        var newUser = User()
        newUser.username = username
        newUser.email = email
        newUser.password = password
        
        // Sign up the user
        newUser.signup { [weak self] result in
            
            switch result {
            case .success(let user):
                
                print("✅ Successfully signed up user \(user)")
                
                // Post a notification that the user has successfully signed up
                NotificationCenter.default.post(name: Notification.Name("login"), object: nil)
                
            case .failure(let error):
                // Failed sign up
                self?.showAlert(description: error.localizedDescription)
            }
        }
    }
    
    private func showAlert(description: String? = nil) {
        let alertController = UIAlertController(
            title: "Sign Up Error",
            message: description ?? "Unknown error occurred",
            preferredStyle: .alert
        )
        let action = UIAlertAction(title: "OK", style: .default)
        alertController.addAction(action)
        present(alertController, animated: true)
    }
}
