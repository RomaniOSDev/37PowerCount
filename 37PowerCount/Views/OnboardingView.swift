//
//  OnboardingView.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import SwiftUI

struct OnboardingView: View {
    @Binding var isPresented: Bool
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Page Indicator
                PageIndicator(currentPage: currentPage, totalPages: 3)
                    .padding(.top, 50)
                
                // Pages
                TabView(selection: $currentPage) {
                    OnboardingPage(
                        image: "bolt.fill",
                        title: "Track Your Power",
                        description: "Measure and analyze your power output in strength and explosive exercises",
                        pageIndex: 0
                    )
                    .tag(0)
                    
                    OnboardingPage(
                        image: "chart.line.uptrend.xyaxis",
                        title: "Analyze Progress",
                        description: "View detailed statistics, trends, and compare your performance with norms",
                        pageIndex: 1
                    )
                    .tag(1)
                    
                    OnboardingPage(
                        image: "target",
                        title: "Set Goals",
                        description: "Set power goals and track your progress towards achieving them",
                        pageIndex: 2
                    )
                    .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Navigation Buttons
                HStack(spacing: 20) {
                    if currentPage > 0 {
                        Button {
                            withAnimation {
                                currentPage -= 1
                            }
                        } label: {
                            Text("Previous")
                                .font(.headline)
                                .foregroundColor(.appTextPrimary)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.appElementBackground)
                                .cornerRadius(12)
                        }
                    }
                    
                    Button {
                        if currentPage < 2 {
                            withAnimation {
                                currentPage += 1
                            }
                        } else {
                            completeOnboarding()
                        }
                    } label: {
                        Text(currentPage < 2 ? "Next" : "Get Started")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.appAccent)
                            .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
    }
    
    private func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        withAnimation {
            isPresented = false
        }
    }
}

struct OnboardingPage: View {
    let image: String
    let title: String
    let description: String
    let pageIndex: Int
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Image
            Image(systemName: image)
                .font(.system(size: 100))
                .foregroundColor(.appAccent)
                .padding()
            
            // Title
            Text(title)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.appTextPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            // Description
            Text(description)
                .font(.system(size: 18))
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .lineSpacing(4)
            
            Spacer()
        }
    }
}

struct PageIndicator: View {
    let currentPage: Int
    let totalPages: Int
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalPages, id: \.self) { index in
                Circle()
                    .fill(index == currentPage ? Color.appAccent : Color.appElementBackground)
                    .frame(width: index == currentPage ? 24 : 8, height: 8)
                    .animation(.spring(response: 0.3), value: currentPage)
            }
        }
        .padding()
    }
}

#Preview {
    OnboardingView(isPresented: .constant(true))
}


