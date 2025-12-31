//
//  MainDashboardView.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import SwiftUI

struct MainDashboardView: View {
    @StateObject private var measurementVM = MeasurementViewModel()
    @StateObject private var profileVM = ProfileViewModel()
    @StateObject private var goalsVM = GoalsViewModel()
    @State private var showingNewMeasurement = false
    @State private var showingAnalysis = false
    @State private var showingHistory = false
    @State private var showingGoals = false
    @State private var showingSettings = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Current Power Indicator
                    if let peakPower = measurementVM.peakPower {
                        PowerIndicatorCard(power: peakPower, classification: profileVM.powerClassification)
                    } else {
                        EmptyStateCard()
                    }
                    
                    // Quick Actions
                    QuickActionsSection(
                        onNewMeasurement: { showingNewMeasurement = true },
                        onAnalysis: { showingAnalysis = true },
                        onHistory: { showingHistory = true }
                    )
                    
                    // Summary Cards
                    SummarySection(measurementVM: measurementVM, profileVM: profileVM)
                    
                    // Active Goals Preview
                    if !goalsVM.activeGoals.isEmpty {
                        GoalsPreviewSection(goals: Array(goalsVM.activeGoals.prefix(2)), onViewAll: { showingGoals = true })
                    }
                    
                    // Recent Measurements
                    if !measurementVM.measurements.isEmpty {
                        RecentMeasurementsSection(measurements: measurementVM.getRecentMeasurements())
                    }
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("Power Count")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(.appAccent)
                    }
                }
            }
            .sheet(isPresented: $showingNewMeasurement) {
                NewMeasurementView()
            }
            .sheet(isPresented: $showingAnalysis) {
                AnalysisView()
            }
            .sheet(isPresented: $showingHistory) {
                HistoryView()
            }
            .sheet(isPresented: $showingGoals) {
                GoalsView()
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .onAppear {
                goalsVM.checkAndCompleteGoals()
            }
        }
    }
}

struct GoalsPreviewSection: View {
    let goals: [PowerGoal]
    let onViewAll: () -> Void
    @StateObject private var goalsVM = GoalsViewModel()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Active Goals")
                    .font(.headline)
                    .foregroundColor(.appTextPrimary)
                Spacer()
                Button("View All") {
                    onViewAll()
                }
                .font(.subheadline)
                .foregroundColor(.appAccent)
            }
            
            ForEach(goals) { goal in
                CompactGoalCard(goal: goal, viewModel: goalsVM)
            }
        }
    }
}

struct CompactGoalCard: View {
    let goal: PowerGoal
    @ObservedObject var viewModel: GoalsViewModel
    
    var progress: Double {
        viewModel.getProgress(for: goal)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(goal.exercise.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.appTextPrimary)
                Spacer()
                Text("\(Int(progress * 100))%")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.appAccent)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.appElementBackground)
                        .frame(height: 6)
                        .cornerRadius(3)
                    
                    Rectangle()
                        .fill(Color.appAccent)
                        .frame(width: geometry.size.width * progress, height: 6)
                        .cornerRadius(3)
                }
            }
            .frame(height: 6)
            
            Text("Target: \(Int(goal.targetPower)) W • \(goal.daysRemaining) days left")
                .font(.caption)
                .foregroundColor(.appTextSecondary)
        }
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(12)
    }
}

struct PowerIndicatorCard: View {
    let power: Double
    let classification: PowerClass
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Peak Power")
                .font(.headline)
                .foregroundColor(.appTextSecondary)
            
            Text("\(Int(power)) W")
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(.appAccent)
            
            HStack {
                Circle()
                    .fill(classification.color)
                    .frame(width: 12, height: 12)
                Text(classification.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(16)
    }
}

struct EmptyStateCard: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "bolt.fill")
                .font(.system(size: 48))
                .foregroundColor(.appAccent)
            
            Text("No measurements yet")
                .font(.headline)
                .foregroundColor(.appTextSecondary)
            
            Text("Start tracking your power output")
                .font(.subheadline)
                .foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(16)
    }
}

struct QuickActionsSection: View {
    let onNewMeasurement: () -> Void
    let onAnalysis: () -> Void
    let onHistory: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            HStack(spacing: 12) {
                QuickActionButton(
                    title: "New Measurement",
                    icon: "plus.circle.fill",
                    color: .appAccent,
                    action: onNewMeasurement
                )
                
                QuickActionButton(
                    title: "Analysis",
                    icon: "chart.bar.fill",
                    color: .appNeutral,
                    action: onAnalysis
                )
                
                QuickActionButton(
                    title: "History",
                    icon: "clock.fill",
                    color: .appPositive,
                    action: onHistory
                )
            }
        }
    }
}

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(color)
            .cornerRadius(12)
        }
    }
}

struct SummarySection: View {
    @ObservedObject var measurementVM: MeasurementViewModel
    @ObservedObject var profileVM: ProfileViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Summary")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            HStack(spacing: 12) {
                if let peakPower = measurementVM.peakPower {
                    SummaryCard(
                        title: "Peak Power",
                        value: "\(Int(peakPower)) W",
                        color: .appAccent
                    )
                }
                
                if let avgPower = measurementVM.averagePower {
                    SummaryCard(
                        title: "Average Power",
                        value: "\(Int(avgPower)) W",
                        color: .appNeutral
                    )
                }
            }
        }
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.appTextSecondary)
            Text(value)
                .font(.headline)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(12)
    }
}

struct RecentMeasurementsSection: View {
    let measurements: [PowerMeasurement]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Measurements")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            ForEach(measurements.prefix(3)) { measurement in
                MeasurementRow(measurement: measurement)
            }
        }
    }
}

struct MeasurementRow: View {
    let measurement: PowerMeasurement
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(measurement.exercise.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.appTextPrimary)
                
                Text(measurement.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
            
            Spacer()
            
            if let power = measurement.powerInWatts {
                Text("\(Int(power)) W")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.appAccent)
            }
        }
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(12)
    }
}

#Preview {
    MainDashboardView()
}

