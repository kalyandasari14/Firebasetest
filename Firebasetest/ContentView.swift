//
//  ContentView.swift
//  Firebasetest
//
//  Created by kalyan on 3/30/26.
//

import SwiftUI
import FirebaseAuth
import GoogleSignIn
import FirebaseCore
import FirebaseFirestore

struct ContentView: View {
    @State private var userEmail: String = "Not signed in"
    
    var body: some View {
        VStack(spacing: 20) {
            Text(userEmail)
                .font(.headline)
            
            Button("Read from Firestore") {
                readFromFirestore()
            }
            .buttonStyle(.bordered)
        }
        .padding()
    }
    
    
    
    func signInWithGoogle() {
        print("========== SIGN IN BUTTON TAPPED ==========")
        print("🔵 Step 1: Getting root view controller")
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            print("❌ No root view controller")
            return
        }
        print("✅ Got root view controller")
        
        print("🔵 Step 2: Getting client ID")
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            print("❌ No client ID found")
            return
        }
        print("✅ Got client ID: \(clientID)")
        
        print("🔵 Step 3: Configuring Google Sign-In")
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        print("✅ Configured")
        
        print("🔵 Step 4: Showing Google Sign-In popup")
        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) { result, error in
            if let error = error {
                print("❌ Google error: \(error.localizedDescription)")
                return
            }
            print("✅ Google sign-in successful")
            
            print("🔵 Step 5: Extracting tokens")
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString else {
                print("❌ No tokens")
                return
            }
            print("✅ Got tokens")
            
            print("🔵 Step 6: Creating Firebase credential")
            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: user.accessToken.tokenString            )
            print("✅ Created credential")
            
            print("🔵 Step 7: Signing in to Firebase")
            Auth.auth().signIn(with: credential) { authResult, error in
                if let error = error {
                    print("❌ Firebase error: \(error.localizedDescription)")
                    return
                }
                print("✅ Firebase sign-in successful!")
                
                if let email = authResult?.user.email {
                    userEmail = "Signed in as: \(email)"
                    
                    // Write to Firestore
                    print("🔵 Writing to Firestore...")
                    let db = Firestore.firestore()
                    db.collection("users").document("testUser").setData([
                        "email": email,
                        "signedInAt": Date()
                    ]) { error in
                        if let error = error {
                            print("❌ Firestore write error: \(error.localizedDescription)")
                        } else {
                            print("✅ Firestore write successful!")
                        }
                    }
                }
             
            }
        }
    }
    func readFromFirestore() {
        print("🔵 Setting up real-time listener...")
        
        let db = Firestore.firestore()
        db.collection("users").document("testUser").addSnapshotListener { snapshot, error in
            // This closure runs:
            // 1. Immediately with current data
            // 2. Every time the data changes on the server
            
            if let error = error {
                print("❌ Listener error: \(error.localizedDescription)")
                return
            }
            
            guard let snapshot = snapshot, snapshot.exists else {
                print("❌ Document does not exist")
                return
            }
            
            let data = snapshot.data()
            print("🔔 Data updated: \(data ?? [:])")
            
            if let email = data?["email"] as? String {
                userEmail = "Listening... \(email)"
            }
        }
    }
}


#Preview {
    ContentView()
}
