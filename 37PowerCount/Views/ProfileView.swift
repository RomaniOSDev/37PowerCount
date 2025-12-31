//
//  ProfileView.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @StateObject private var statsVM = ExerciseStatisticsViewModel()
    @State private var selectedExercise: ExerciseType?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Power Classification Card
                    PowerClassificationCard(classification: viewModel.powerClassification, score: viewModel.overallPowerScore)
                    
                    // Power by Exercise with Norms Comparison
                    PowerByExerciseWithNormsSection(
                        powerByExercise: viewModel.getPowerByExercise(),
                        statsVM: statsVM,
                        selectedExercise: $selectedExercise
                    )
                    
                    // Recommendations
                    RecommendationsSection(recommendations: viewModel.getRecommendations())
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("Power Profile")
            .sheet(item: $selectedExercise) { exercise in
                ExerciseDetailView(exercise: exercise)
            }
            .onAppear {
                viewModel.updateBaselineMeasurements()
                viewModel.updatePersonalBests()
            }
        }
    }
}

extension ExerciseType: Identifiable {
    public var id: String { rawValue }
}

struct PowerClassificationCard: View {
    let classification: PowerClass
    let score: Double
    
    var body: some View {
        VStack(spacing: 16) {
            Circle()
                .fill(classification.color)
                .frame(width: 80, height: 80)
                .overlay(
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                )
            
            Text(classification.rawValue)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.appTextPrimary)
            
            Text("Power Score: \(Int(score))")
                .font(.subheadline)
                .foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(16)
    }
}

struct PowerByExerciseWithNormsSection: View {
    let powerByExercise: [(exercise: ExerciseType, power: Double)]
    @ObservedObject var statsVM: ExerciseStatisticsViewModel
    @Binding var selectedExercise: ExerciseType?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Power by Exercise")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            if powerByExercise.isEmpty {
                Text("No data available")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(powerByExercise, id: \.exercise) { item in
                    Button {
                        selectedExercise = item.exercise
                    } label: {
                        ExercisePowerRowWithNorms(
                            exercise: item.exercise,
                            power: item.power,
                            comparison: statsVM.getComparisonWithNorms(for: item.exercise)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(12)
    }
}

struct ExercisePowerRowWithNorms: View {
    let exercise: ExerciseType
    let power: Double
    let comparison: (current: Double?, min: Double, max: Double, level: PowerClass)?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(exercise.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.appTextPrimary)
                Spacer()
                HStack(spacing: 4) {
                    Text("\(Int(power)) W")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.appAccent)
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                }
            }
            
            GeometryReader { geometry in
                Rectangle()
                    .fill(Color.appAccent)
                    .frame(width: geometry.size.width * min(CGFloat(power) / 3000, 1), height: 8)
                    .cornerRadius(4)
            }
            .frame(height: 8)
            
            if let comparison = comparison {
                HStack {
                    Circle()
                        .fill(comparison.level.color)
                        .frame(width: 8, height: 8)
                    Text("\(comparison.level.rawValue) • Norm: \(Int(comparison.min))-\(Int(comparison.max)) W")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct PowerByExerciseSection: View {
    let powerByExercise: [(exercise: ExerciseType, power: Double)]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Power by Exercise")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            if powerByExercise.isEmpty {
                Text("No data available")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(powerByExercise, id: \.exercise) { item in
                    ExercisePowerRow(exercise: item.exercise, power: item.power)
                }
            }
        }
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(12)
    }
}

struct ExercisePowerRow: View {
    let exercise: ExerciseType
    let power: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(exercise.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.appTextPrimary)
                Spacer()
                Text("\(Int(power)) W")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.appAccent)
            }
            
            GeometryReader { geometry in
                Rectangle()
                    .fill(Color.appAccent)
                    .frame(width: geometry.size.width * min(CGFloat(power) / 3000, 1), height: 8)
                    .cornerRadius(4)
            }
            .frame(height: 8)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ProfileView()
}

