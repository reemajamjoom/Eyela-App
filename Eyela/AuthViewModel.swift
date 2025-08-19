//
//  AuthViewModel.swift
//  Eyela
//
//  Created by Reema Jamjoom on 17/02/2025.
//
import SwiftUI
import FirebaseAuth

class AuthViewModel: ObservableObject {
    @Published var user: User? = nil
    @Published var isSignedIn: Bool = false
    @Published var errorMessage: String? // Store error message
    @Published var showError = false // Control UI error visibility

    init() {
        self.user = Auth.auth().currentUser
        self.isSignedIn = user != nil
    }

    // Sign Up method with completion handler
    func signUp(email: String, password: String, completion: @escaping (Bool) -> Void) {
        guard isValidEmail(email) else {
            DispatchQueue.main.async {
                self.errorMessage = "Please enter a valid email address."
                self.showError = true
            }
            completion(false)
            return
        }

        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            DispatchQueue.main.async {
                if let error = error as NSError? {
                    if error.code == AuthErrorCode.emailAlreadyInUse.rawValue {
                        self.errorMessage = "An account already exists with this email."
                    } else {
                        self.errorMessage = error.localizedDescription
                    }
                    self.showError = true
                    completion(false)
                    return
                }

                self.user = result?.user
                self.isSignedIn = true
                self.errorMessage = nil
                self.showError = false
                completion(true)
            }
        }
    }

    // Sign In method with completion handler
    func signIn(email: String, password: String, completion: @escaping (Bool) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            DispatchQueue.main.async {
                if let error = error {
                    self.errorMessage = error.localizedDescription
                    self.showError = true
                    completion(false)
                    return
                }
                self.user = result?.user
                self.isSignedIn = true
                self.errorMessage = nil
                self.showError = false
                completion(true)
            }
        }
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
            DispatchQueue.main.async {
                self.user = nil
                self.isSignedIn = false
                self.errorMessage = nil
                self.showError = false
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = error.localizedDescription
                self.showError = true
            }
        }
    }

    private func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }
}
