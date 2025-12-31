//
//  AnalysisView.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import SwiftUI

struct AnalysisView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AnalysisViewModel()
    @State private var selectedExercise: ExerciseType?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Filters
                    FilterSection(viewModel: viewModel, selectedExercise: $selectedExercise)
                    
                    // Trend Analysis
                    if let analysis = viewModel.analysis {
                        TrendCard(analysis: analysis)
                    }
                    
                    // Power Over Time Chart
                    if !viewModel.filteredMeasurements.isEmpty {
                        PowerChartView(data: viewModel.getPowerByDate())
                    }
                    
                    // Exercise Comparison
                    ExerciseComparisonChart(data: viewModel.getPowerByExercise())
                    
                    // Recommendations
                    if let analysis = viewModel.analysis, !analysis.recommendations.isEmpty {
                        RecommendationsSection(recommendations: analysis.recommendations)
                    }
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("Power Analysis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                viewModel.selectedExercise = selectedExercise
                viewModel.performAnalysis()
            }
            .onChange(of: selectedExercise) { newValue in
                viewModel.selectedExercise = newValue
                viewModel.performAnalysis()
            }
        }
    }
}

struct FilterSection: View {
    @ObservedObject var viewModel: AnalysisViewModel
    @Binding var selectedExercise: ExerciseType?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Filters")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            Picker("Exercise", selection: $selectedExercise) {
                Text("All Exercises").tag(nil as ExerciseType?)
                ForEach(ExerciseType.allCases, id: \.self) { exercise in
                    Text(exercise.rawValue).tag(exercise as ExerciseType?)
                }
            }
            .pickerStyle(.menu)
        }
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(12)
    }
}

struct TrendCard: View {
    let analysis: PowerAnalysis
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Trend Analysis")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            HStack {
                Circle()
                    .fill(analysis.trend.color)
                    .frame(width: 12, height: 12)
                Text(analysis.trend.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.appTextPrimary)
            }
            
            if !analysis.strengths.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Strengths:")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                    ForEach(analysis.strengths, id: \.self) { exercise in
                        Text("• \(exercise.rawValue)")
                            .font(.caption)
                            .foregroundColor(.appPositive)
                    }
                }
            }
            
            if !analysis.weaknesses.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Weaknesses:")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                    ForEach(analysis.weaknesses, id: \.self) { exercise in
                        Text("• \(exercise.rawValue)")
                            .font(.caption)
                            .foregroundColor(.appNegative)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(12)
    }
}

struct PowerChartView: View {
    let data: [(date: Date, power: Double)]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Power Over Time")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            SimpleLineChart(data: data)
                .frame(height: 200)
        }
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(12)
    }
}

struct SimpleLineChart: View {
    let data: [(date: Date, power: Double)]
    
    var body: some View {
        GeometryReader { geometry in
            let maxPower = data.map { $0.power }.max() ?? 1
            let minPower = data.map { $0.power }.min() ?? 0
            let range = maxPower - minPower
            
            Path { path in
                guard !data.isEmpty else { return }
                
                for (index, point) in data.enumerated() {
                    let x = CGFloat(index) * (geometry.size.width / max(CGFloat(data.count - 1), 1))
                    let normalizedPower = range > 0 ? (point.power - minPower) / range : 0.5
                    let y = geometry.size.height * (1 - CGFloat(normalizedPower))
                    
                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
            }
            .stroke(Color.appAccent, lineWidth: 2)
        }
    }
}

struct ExerciseComparisonChart: View {
    let data: [ExerciseType: [Double]]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Exercise Comparison")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            if data.isEmpty {
                Text("No data available")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(Array(data.keys.sorted(by: { $0.rawValue < $1.rawValue })), id: \.self) { exercise in
                    if let powers = data[exercise], let avg = powers.isEmpty ? nil : powers.reduce(0, +) / Double(powers.count) {
                        ExerciseBarRow(exercise: exercise, averagePower: avg)
                    }
                }
            }
        }
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(12)
    }
}

struct ExerciseBarRow: View {
    let exercise: ExerciseType
    let averagePower: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(exercise.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.appTextPrimary)
                Spacer()
                Text("\(Int(averagePower)) W")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.appAccent)
            }
            
            GeometryReader { geometry in
                Rectangle()
                    .fill(Color.appAccent)
                    .frame(width: geometry.size.width * min(CGFloat(averagePower) / 3000, 1), height: 8)
                    .cornerRadius(4)
            }
            .frame(height: 8)
        }
        .padding(.vertical, 4)
    }
}

struct RecommendationsSection: View {
    let recommendations: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recommendations")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            ForEach(recommendations, id: \.self) { recommendation in
                HStack(alignment: .top, spacing: 8) {
                    Text("•")
                        .foregroundColor(.appAccent)
                    Text(recommendation)
                        .font(.subheadline)
                        .foregroundColor(.appTextSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(12)
    }
}

#Preview {
    AnalysisView()
}

