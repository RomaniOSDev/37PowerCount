//
//  NewMeasurementView.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import SwiftUI

struct NewMeasurementView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = MeasurementViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Exercise")) {
                    Picker("Exercise", selection: $viewModel.exerciseType) {
                        ForEach(ExerciseType.allCases, id: \.self) { exercise in
                            Text(exercise.rawValue).tag(exercise)
                        }
                    }
                }
                
                Section(header: Text("Weight")) {
                    HStack {
                        TextField("Weight (kg)", text: $viewModel.weight)
                            .keyboardType(.decimalPad)
                            .onChange(of: viewModel.weight) { _ in
                                viewModel.calculatePower()
                            }
                        Text("kg")
                            .foregroundColor(.appTextSecondary)
                    }
                }
                
                Section(header: Text("Additional Parameters")) {
                    let ideal = viewModel.exerciseType.idealMeasurement
                    
                    if ideal.hasVelocity {
                        HStack {
                            TextField("Velocity (m/s)", text: $viewModel.velocity)
                                .keyboardType(.decimalPad)
                                .onChange(of: viewModel.velocity) { _ in
                                    viewModel.calculatePower()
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
                                    viewModel.calculatePower()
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
                                    viewModel.calculatePower()
                                }
                            Text("s")
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                    
                    HStack {
                        TextField("Reps (optional)", text: $viewModel.reps)
                            .keyboardType(.numberPad)
                        Text("reps")
                            .foregroundColor(.appTextSecondary)
                    }
                }
                
                if let power = viewModel.calculatedPower {
                    Section(header: Text("Calculated Power")) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Power:")
                                    .foregroundColor(.appTextSecondary)
                                Spacer()
                                Text("\(Int(power)) W")
                                    .font(.headline)
                                    .foregroundColor(.appAccent)
                            }
                            
                            if let powerToWeight = viewModel.calculatedPowerToWeight {
                                HStack {
                                    Text("Power/Weight:")
                                        .foregroundColor(.appTextSecondary)
                                    Spacer()
                                    Text(String(format: "%.2f W/kg", powerToWeight))
                                        .font(.headline)
                                        .foregroundColor(.appAccent)
                                }
                            }
                        }
                    }
                }
                
                Section(header: Text("Notes")) {
                    TextField("Add notes (optional)", text: $viewModel.notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("New Measurement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        viewModel.saveMeasurement()
                        dismiss()
                    }
                    .disabled(viewModel.calculatedPower == nil)
                }
            }
        }
    }
}

#Preview {
    NewMeasurementView()
}


