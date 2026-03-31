//
//  FirebasetestApp.swift
//  Firebasetest
//
//  Created by kalyan on 3/30/26.
//

import SwiftUI
import FirebaseCore

@main
struct FirebasetestApp: App {
    
    init(){
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
