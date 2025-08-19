//
//  CreateAccountView.swift
//  Eyela
//
//  Created by Reema Jamjoom on 21/11/2024.
//
import SwiftUI
import FirebaseAuth

struct CreateAccountView: View {
    @StateObject private var viewModel = AuthViewModel()
    @State private var email = ""
    @State private var password = ""
    @State private var navigateToMainView = false
    @State private var showSuccessAlert = false
    @State private var showErrorAlert = false
    @State private var errorMessage: String? = nil
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        NavigationStack {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()

                VStack {
                    HStack {
                        

                        Spacer()

                        Image(systemName: "globe")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 30, height: 30)
                            .foregroundColor(.black)
                    }
                    .padding([.top, .horizontal])

                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 250)
                        .padding(.top, 40)

                    Text("Create Account")
                        .fontWeight(.bold)
                        .font(.system(size: 24, design: .serif))
                        .foregroundColor(Color("BackgroundColor2"))
                        .padding(.bottom, 5)

                    VStack(alignment: .leading, spacing: 15) {
                        Text("Email:")
                            .foregroundColor(.black)
                            .font(.system(size: 19, weight: .semibold))
                            .padding(.leading, 15)
                            .padding(5)

                        ZStack {
                            Capsule()
                                .strokeBorder(Color.black, lineWidth: 1)
                                .background(Capsule().fill(Color.white))
                                .frame(width: 310, height: 60)

                            TextField("", text: $email)
                                .padding(.horizontal, 35)
                                .foregroundColor(.black)
                                .font(.system(size: 18))
                                .autocapitalization(.none)
                                .keyboardType(.emailAddress)
                        }

                        Text("Password:")
                            .foregroundColor(.black)
                            .font(.system(size: 19, weight: .semibold))
                            .padding(.leading, 15)
                            .padding(5)

                        ZStack {
                            Capsule()
                                .strokeBorder(Color.black, lineWidth: 1)
                                .background(Capsule().fill(Color.white))
                                .frame(width: 310, height: 60)

                            SecureField("", text: $password)
                                .padding(.horizontal, 35)
                                .foregroundColor(.black)
                                .font(.system(size: 18))
                        }

                        if viewModel.showError, let errorMessage = viewModel.errorMessage {
                            HStack {
                                Text(errorMessage)
                                    .foregroundColor(.red)
                                    .font(.system(size: 14))
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity)
                            }
                            .padding(.top, 5)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 35)

                    CustomButtonMedium(title: "Create Account") {
                        viewModel.signUp(email: email, password: password) { success in
                            if success {
                                showSuccessAlert = true
                            }
                        }
                    }

                    Spacer()

                    NavigationLink(destination: SignInView()) {
                        Text("Sign In")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color("ArrowColor"))
                            .underline()
                            .padding(.bottom, 70)
                    }
                }
            }
            .alert(isPresented: $showSuccessAlert) {
                Alert(
                    title: Text("Success!"),
                    message: Text("Account created successfully."),
                    dismissButton: .default(Text("OK")) {
                        navigateToMainView = true
                    }
                )
            }
            .navigationDestination(isPresented: $navigateToMainView) {
                MainView()
            }
        }
    }
}


struct CustomButtonMedium: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 30)
                    .stroke(Color.black, lineWidth: 1)
                    .fill(Color("ShadowColor"))
                    .offset(x: 5, y: 5)
                    .frame(width: 260, height: 70)

                RoundedRectangle(cornerRadius: 25)
                    .fill(Color.white)
                    .frame(width: 260, height: 70)
                    .overlay(
                        RoundedRectangle(cornerRadius: 30)
                            .stroke(Color.black, lineWidth: 1)
                    )
                    .padding(5)

                HStack {
                    Text(title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color.black)
                    Spacer()
                    Image(systemName: "arrow.right")
                        .foregroundColor(Color("ArrowColor"))
                }
                .padding(.horizontal, 100)
            }
            .padding(.horizontal, 10)
        }
    }
}
