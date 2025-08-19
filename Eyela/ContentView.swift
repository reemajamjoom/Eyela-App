//
//  ContentView.swift
//  Eyela
//
//  Created by Reema Jamjoom on 21/11/2024.
//

import SwiftUI
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import Firebase
import SwiftData
import FirebaseAppCheck



class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        FirebaseApp.configure()
        
        
        return true
    }
}

@main
struct EyelaApp: App {
    init() {
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] != "1" {
            FirebaseApp.configure()
            
           
        }
    }

    var body: some Scene {
        WindowGroup {
            SignInView()
        }
    }
}

// Preview for MainView
#Preview {
    MainView()
        
}
