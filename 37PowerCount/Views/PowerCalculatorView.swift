//
//  PowerCalculatorView.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import SwiftUI

struct PowerCalculatorView: View {
    @StateObject private var viewModel = CalculatorViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Exercise Type")) {
                    Picker("Exercise", selection: $viewModel.selectedExercise) {
                        ForEach(ExerciseType.allCases, id: \.self) { exercise in
                            Text(exercise.rawValue).tag(exercise)
                        }
                    }
                    .onChange(of: viewModel.selectedExercise) { _ in
                        viewModel.calculate()
                    }
                }
                
                Section(header: Text("Input Parameters")) {
                    let ideal = viewModel.selectedExercise.idealMeasurement
                    
                    HStack {
                        TextField("Weight (kg)", text: $viewModel.weight)
                            .keyboardType(.decimalPad)
                            .onChange(of: viewModel.weight) { _ in
                                viewModel.calculate()
                            }
                        Text("kg")
                            .foregroundColor(.appTextSecondary)
                    }
                    
                    if ideal.hasVelocity {
                        HStack {
                            TextField("Velocity (m/s)", text: $viewModel.velocity)
                                .keyboardType(.decimalPad)
                                .onChange(of: viewModel.velocity) { _ in
                                    viewModel.calculate()
                                }
                            Text("m/s")
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                    
                    if ideal.hasHeight {
                        HStack {
                            TextField("Height (m)", text: $viewModel.height)
                                .keyboardType(.decimalPad)
                                .onChange(of: viewModel.height) { _ in
                                    viewModel.calculate()
                                }
                            Text("m")
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                    
                    if ideal.hasTime {
                        HStack {
                            TextField("Time (s)", text: $viewModel.time)
                                .keyboardType(.decimalPad)
                                .onChange(of: viewModel.time) { _ in
                                    viewModel.calculate()
                                }
                            Text("s")
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                    
                    HStack {
                        TextField("Body Weight (kg)", text: $viewModel.bodyWeight)
                            .keyboardType(.decimalPad)
                            .onChange(of: viewModel.bodyWeight) { _ in
                                viewModel.calculate()
                            }
                        Text("kg")
                            .foregroundColor(.appTextSecondary)
                    }
                }
                
                if let power = viewModel.calculatedPower {
                    Section(header: Text("Results")) {
                        VStack(alignment: .leading, spacing: 12) {
                            ResultRow(label: "Power", value: "\(Int(power)) W", color: .appAccent)
                            
                            if let relativePower = viewModel.calculatedRelativePower {
                                ResultRow(label: "Relative Power", value: String(format: "%.2f W/kg", relativePower), color: .appNeutral)
                            }
                            
                            if let hp = viewModel.calculatedHorsepower {
                                ResultRow(label: "Horsepower", value: String(format: "%.2f HP", hp), color: .appPositive)
                            }
                        }
                    }
                    
                    Section(header: Text("Power Norms")) {
                        ForEach([PowerClass.beginner, .intermediate, .advanced, .elite, .worldClass], id: \.self) { level in
                            let norms = viewModel.getPowerNorms(for: level)
                            if norms.min > 0 {
                                PowerNormRow(level: level, min: norms.min, max: norms.max, current: power)
                            }
                        }
                    }
                    
                    if !viewModel.previousResults.isEmpty {
                        Section(header: Text("Comparison with Previous")) {
                            let comparison = viewModel.compareWithPrevious()
                            if let avg = comparison.average {
                                ComparisonRow(label: "Average", value: "\(Int(avg)) W", current: power, average: avg)
                            }
                            if let max = comparison.max {
                                ComparisonRow(label: "Maximum", value: "\(Int(max)) W", current: power, average: max)
                            }
                        }
                    }
                }
                
                Section(header: Text("Formula")) {
                    Text(formulaText)
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                }
            }
            .navigationTitle("Power Calculator")
        }
    }
    
    private var formulaText: String {
        let ideal = viewModel.selectedExercise.idealMeasurement
        if ideal.hasVelocity {
            return "P = m × g × v\nWhere: P = Power (W), m = mass (kg), g = 9.81 m/s², v = velocity (m/s)"
        } else if ideal.hasHeight && ideal.hasTime {
            return "P = (m × g × h) / t\nWhere: P = Power (W), m = mass (kg), g = 9.81 m/s², h = height (m), t = time (s)"
        } else {
            return "P = Work / t\nWhere: P = Power (W), Work = Force × Distance, t = time (s)"
        }
    }
}

struct ResultRow: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.appTextSecondary)
            Spacer()
            Text(value)
                .font(.headline)
                .foregroundColor(color)
        }
    }
}

struct PowerNormRow: View {
    let level: PowerClass
    let min: Double
    let max: Double
    let current: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Circle()
                    .fill(level.color)
                    .frame(width: 8, height: 8)
                Text(level.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.appTextPrimary)
            }
            
            HStack {
                Text("\(Int(min)) - \(Int(max)) W")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
                Spacer()
                if current >= min && current <= max {
                    Text("✓ In range")
                        .font(.caption)
                        .foregroundColor(.appPositive)
                } else if current < min {
                    Text("Below")
                        .font(.caption)
                        .foregroundColor(.appNegative)
                } else {
                    Text("Above")
                        .font(.caption)
                        .foregroundColor(.appPositive)
                }
            }
        }
    }
}

struct ComparisonRow: View {
    let label: String
    let value: String
    let current: Double
    let average: Double
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.appTextSecondary)
            Spacer()
            Text(value)
                .foregroundColor(.appTextSecondary)
            Spacer()
            let diff = ((current - average) / average) * 100
            Text(String(format: "%.1f%%", diff))
                .font(.subheadline)
                .foregroundColor(diff >= 0 ? .appPositive : .appNegative)
        }
    }
}

#Preview {
    PowerCalculatorView()
}


