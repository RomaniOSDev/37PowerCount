//
//  SettingsView.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import SwiftUI
import UIKit
import StoreKit

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @State private var showingPrivacy = false
    @State private var showingTerms = false
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    SettingsRow(
                        icon: "star.fill",
                        title: "Rate Us",
                        color: .appAccent
                    ) {
                        rateApp()
                    }
                    
                    SettingsRow(
                        icon: "lock.shield.fill",
                        title: "Privacy Policy",
                        color: .appNeutral
                    ) {
                        openPrivacyPolicy()
                    }
                    
                    SettingsRow(
                        icon: "doc.text.fill",
                        title: "Terms of Service",
                        color: .appPositive
                    ) {
                        openTermsOfService()
                    }
                }
                
                Section(header: Text("About")) {
                    HStack {
                        Text("Version")
                            .foregroundColor(.appTextPrimary)
                        Spacer()
                        Text(getAppVersion())
                            .foregroundColor(.appTextSecondary)
                    }
                    
                    HStack {
                        Text("Build")
                            .foregroundColor(.appTextPrimary)
                        Spacer()
                        Text(getBuildNumber())
                            .foregroundColor(.appTextSecondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func rateApp() {
        // App Store URL - замените на реальный App Store ID вашего приложения
        SKStoreReviewController.requestReview()
    }
    
    private func openPrivacyPolicy() {
        if let url = URL(string: "https://www.termsfeed.com/live/eea68e19-e5cc-4929-b734-aa0ad02cf5ad") {
            UIApplication.shared.open(url)
        }
    }
    
    private func openTermsOfService() {
        if let url = URL(string: "https://www.termsfeed.com/live/0b61c27b-0297-41a4-92a6-8d0049de9cb9") {
            UIApplication.shared.open(url)
        }
    }
    
    private func getAppVersion() -> String {
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            return version
        }
        return "1.0"
    }
    
    private func getBuildNumber() -> String {
        if let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
            return build
        }
        return "1"
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .frame(width: 24)
                
                Text(title)
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
        }
    }
}

#Preview {
    SettingsView()
}

