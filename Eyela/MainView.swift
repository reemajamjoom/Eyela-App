//
//  MainView.swift
//  Eyela
//
//  Created by Reema Jamjoom on 21/11/2024.
//
import SwiftUI

struct LanguageKey: EnvironmentKey {
    static var defaultValue: String = "en" // Default language is English
}

extension EnvironmentValues {
    var language: String {
        get { self[LanguageKey.self] }
        set { self[LanguageKey.self] = newValue }
    }
}

struct MainView: View {
    @Environment(\.language) var language // Get the current language from the environment
    @State private var selectedLanguage: String = "English"

    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor2")
                    .ignoresSafeArea()

                VStack {
                    HStack {
                        // Left: Globe
                        Menu {
                            Button(action: {
                                changeLanguage(to: "en")
                            }) { Text("English") }
                            Button(action: {
                                changeLanguage(to: "ar")
                            }) { Text("Arabic") }
                            Button(action: {
                                changeLanguage(to: "es")
                            }) { Text("Spanish") }
                        } label: {
                            Image(systemName: "globe")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 30, height: 30)
                                .foregroundColor(.black)
                                
                        }

                        Spacer()

                        // Right: Person Icon
                        NavigationLink(destination: MyAccountView()) {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 30, height: 30)
                                .foregroundColor(.black)
                                
                        }
                    }.padding(.top, 30)
                        .padding(.horizontal, 30)
                    

                    // Logo
                    Image("logo2") // Add your logo image to the Assets folder
                        .resizable()
                        .scaledToFit()
                        .frame(height: 250)
                        .padding(.bottom, 30)
                        .padding(.top, 80)

                    // Buttons
                    NavigationLink(destination: VisionView()) {
                        CustomButton(title: "Object Detection")
                    }
                    NavigationLink(destination: TextDetectionView()) {
                        CustomButton(title: "Text Detection")
                    }
                    NavigationLink(destination: MyAccountView()) {
                        CustomButton(title: "Fridge Detection")
                    }
                }
                .padding(.bottom, 170)
            }
            .onAppear {
                // Update language setting when the view appears
                setAppLanguage(language: selectedLanguage)
            }
        }
    }
     
    // Function to change the language
    func changeLanguage(to languageCode: String) {
        // Update the selected language
        selectedLanguage = languageCode
        
        // Set language in UserDefaults (this will change language across the app)
        UserDefaults.standard.set([languageCode], forKey: "AppleLanguages")
        UserDefaults.standard.synchronize()

        // Force reload of the app's root view to reflect the language change
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            if let rootViewController = windowScene.windows.first?.rootViewController {
                rootViewController.view.setNeedsLayout()
            }
        }
    }

    // Set the app's language based on the selected language
    func setAppLanguage(language: String) {
        // You can load different localized strings here based on language
        // For example, load .strings files for different languages
    }
}



struct CustomButton: View {
    let title: String
    
    var body: some View {
        ZStack {
            // Bottom shadow layer
            RoundedRectangle(cornerRadius: 25)
                .stroke(Color.black, lineWidth: 1) // Black border
                .fill(Color("ShadowColor")) // Add this color in Assets (light yellowish tone)
                .offset(x: 5, y: 5) // Slight offset for shadow
                
                .frame(width: 300,height: 70)
            
            // Main button layer
            RoundedRectangle(cornerRadius: 25)
                .fill(Color.white) // Button background color
                .frame(width: 300,height: 70)
                .overlay(
                    RoundedRectangle(cornerRadius: 25)
                        .stroke(Color.black, lineWidth: 1) // Black border
                )
                .padding(5)
            // Text with arrow
            HStack {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color.black)
                Spacer()
                Image(systemName: "arrow.right") // Arrow icon
                    .foregroundColor(Color("ArrowColor")) // Add this reddish tone in Assets
            }
            .padding(.horizontal, 100)
        }
        .padding(.horizontal, 10)
    }
}
