//
//  AppSession.swift
//  Banking App
//
//  Created by Ankush Gupta on 15/12/26.
//


import Foundation
import Combine

@MainActor
final class AppSession: ObservableObject {

    @Published private(set) var isAuthenticated: Bool

    private let sessionKey = "isUserLoggedIn"

    init() {
        self.isAuthenticated = UserDefaults.standard.bool(
            forKey: sessionKey
        )
    }

    func signIn() {
        UserDefaults.standard.set(true, forKey: sessionKey)
        isAuthenticated = true
    }

    func signOut() {
        UserDefaults.standard.set(false, forKey: sessionKey)
        isAuthenticated = false
    }
}