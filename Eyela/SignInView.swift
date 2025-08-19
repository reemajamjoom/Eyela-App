//
//  SignInView.swift
//  Eyela
//
//  Created by Reema Jamjoom on 21/11/2024.
//
import SwiftUI

struct SignInView: View {
    @StateObject private var viewModel = AuthViewModel()
    @State private var email = ""
    @State private var password = ""
    @Environment(\.presentationMode) var presentationMode
    @State private var showSuccessAlert = false
    @State private var navigateToMainView = false
    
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
                    
                    Text("Sign In")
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
                            Text(errorMessage)
                                .foregroundColor(.red)
                                .font(.system(size: 14))
                                .padding(.top, 5)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 35)
                    
                    CustomButtonSmall(title: "Sign In") {
                        viewModel.signIn(email: email, password: password) { success in
                            if success {
                                showSuccessAlert = true
                            }
                        }
                    }
                    
                    Spacer()
                    
                    NavigationLink(destination: CreateAccountView()) {
                        Text("Create Account")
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
                    message: Text("Signed in successfully."),
                    dismissButton: .default(Text("OK")) {
                        navigateToMainView = true
                    }
                )
            }
            .navigationDestination(isPresented: $navigateToMainView) {
                MainView()
            }
        }
    }}


struct CustomButtonSmall: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 30)
                    .stroke(Color.black, lineWidth: 1)
                    .fill(Color("ShadowColor"))
                    .offset(x: 5, y: 5)
                    .frame(width: 200, height: 70)

                RoundedRectangle(cornerRadius: 25)
                    .fill(Color.white)
                    .frame(width: 200, height: 70)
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
                .padding(.horizontal, 140)
            }
            .padding(.horizontal, 10)
        }
    }
}
