//
//  ExerciseDetailView.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import SwiftUI

struct ExerciseDetailView: View {
    let exercise: ExerciseType
    @StateObject private var statsVM = ExerciseStatisticsViewModel()
    @StateObject private var measurementVM = MeasurementViewModel()
    @Environment(\.dismiss) var dismiss
    
    var statistics: ExerciseStatistics {
        statsVM.getStatistics(for: exercise)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Statistics Cards
                    StatisticsGrid(statistics: statistics)
                    
                    // Comparison with Norms
                    if let comparison = statistics.comparisonWithNorms {
                        NormsComparisonCard(comparison: comparison, exercise: exercise)
                    }
                    
                    // Power Trend
                    if statistics.measurements.count >= 2 {
                        PowerTrendCard(statistics: statistics, data: statsVM.getPowerByDate(for: exercise))
                    }
                    
                    // Recent Measurements
                    if !statistics.measurements.isEmpty {
                        ExerciseRecentMeasurementsSection(measurements: Array(statistics.measurements.sorted { $0.date > $1.date }.prefix(10)))
                    }
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle(exercise.rawValue)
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
}

struct StatisticsGrid: View {
    let statistics: ExerciseStatistics
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Statistics")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                StatCard(
                    title: "Best",
                    value: statistics.bestPower.map { "\(Int($0)) W" } ?? "N/A",
                    color: .appAccent
                )
                
                StatCard(
                    title: "Average",
                    value: statistics.averagePower.map { "\(Int($0)) W" } ?? "N/A",
                    color: .appNeutral
                )
            }
            
            HStack(spacing: 12) {
                StatCard(
                    title: "Min",
                    value: statistics.minPower.map { "\(Int($0)) W" } ?? "N/A",
                    color: .appTextSecondary
                )
                
                StatCard(
                    title: "Total",
                    value: "\(statistics.totalMeasurements)",
                    color: .appPositive
                )
            }
        }
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(12)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.appTextSecondary)
            Text(value)
                .font(.headline)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.appBackground)
        .cornerRadius(8)
    }
}

struct NormsComparisonCard: View {
    let comparison: (current: Double?, min: Double, max: Double, level: PowerClass)
    let exercise: ExerciseType
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Comparison with Norms")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            HStack {
                Circle()
                    .fill(comparison.level.color)
                    .frame(width: 12, height: 12)
                Text(comparison.level.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.appTextPrimary)
            }
            
            if let current = comparison.current {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Your Average:")
                            .font(.subheadline)
                            .foregroundColor(.appTextSecondary)
                        Spacer()
                        Text("\(Int(current)) W")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.appAccent)
                    }
                    
                    HStack {
                        Text("Norm Range:")
                            .font(.subheadline)
                            .foregroundColor(.appTextSecondary)
                        Spacer()
                        Text("\(Int(comparison.min)) - \(Int(comparison.max)) W")
                            .font(.subheadline)
                            .foregroundColor(.appTextSecondary)
                    }
                    
                    // Progress indicator
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.appElementBackground)
                                .frame(height: 8)
                                .cornerRadius(4)
                            
                            let range = comparison.max - comparison.min
                            let position = (current - comparison.min) / range
                            let width = min(max(position, 0), 1.0)
                            
                            Rectangle()
                                .fill(comparison.level.color)
                                .frame(width: geometry.size.width * width, height: 8)
                                .cornerRadius(4)
                        }
                    }
                    .frame(height: 8)
                    
                    if current < comparison.min {
                        Text("Below norm - Keep training!")
                            .font(.caption)
                            .foregroundColor(.appNegative)
                    } else if current > comparison.max {
                        Text("Above norm - Excellent!")
                            .font(.caption)
                            .foregroundColor(.appPositive)
                    } else {
                        Text("Within norm range")
                            .font(.caption)
                            .foregroundColor(.appPositive)
                    }
                }
            }
        }
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(12)
    }
}

struct PowerTrendCard: View {
    let statistics: ExerciseStatistics
    let data: [(date: Date, power: Double)]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Power Trend")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            HStack {
                Circle()
                    .fill(statistics.trend.color)
                    .frame(width: 12, height: 12)
                Text(statistics.trend.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.appTextPrimary)
            }
            
            SimpleLineChart(data: data)
                .frame(height: 150)
        }
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(12)
    }
}

struct ExerciseRecentMeasurementsSection: View {
    let measurements: [PowerMeasurement]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Measurements")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            ForEach(measurements) { measurement in
                MeasurementRow(measurement: measurement)
            }
        }
    }
}

#Preview {
    ExerciseDetailView(exercise: .squat)
}

