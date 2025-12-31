//
//  HistoryView.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import SwiftUI

struct HistoryView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = MeasurementViewModel()
    @State private var selectedExercise: ExerciseType?
    @State private var showingDeleteAlert = false
    @State private var measurementToDelete: PowerMeasurement?
    
    var filteredMeasurements: [PowerMeasurement] {
        var filtered = viewModel.measurements
        
        if let exercise = selectedExercise {
            filtered = filtered.filter { $0.exercise == exercise }
        }
        
        return filtered.sorted { $0.date > $1.date }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Filters
                FilterBar(selectedExercise: $selectedExercise)
                
                // Measurements List
                if filteredMeasurements.isEmpty {
                    EmptyHistoryView()
                } else {
                    List {
                        ForEach(filteredMeasurements) { measurement in
                            MeasurementDetailRow(measurement: measurement)
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        measurementToDelete = measurement
                                        showingDeleteAlert = true
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .background(Color.appBackground)
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("Delete Measurement", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    if let measurement = measurementToDelete {
                        viewModel.deleteMeasurement(measurement)
                    }
                }
            } message: {
                Text("Are you sure you want to delete this measurement?")
            }
        }
    }
}

struct FilterBar: View {
    @Binding var selectedExercise: ExerciseType?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                FilterChip(title: "All", isSelected: selectedExercise == nil) {
                    selectedExercise = nil
                }
                
                ForEach(ExerciseType.allCases, id: \.self) { exercise in
                    FilterChip(title: exercise.rawValue, isSelected: selectedExercise == exercise) {
                        selectedExercise = exercise
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
        .background(Color.appElementBackground)
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.appAccent : Color.clear)
                .foregroundColor(isSelected ? .white : .appTextPrimary)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color.appAccent : Color.appTextSecondary, lineWidth: 1)
                )
        }
    }
}

struct MeasurementDetailRow: View {
    let measurement: PowerMeasurement
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(measurement.exercise.rawValue)
                    .font(.headline)
                    .foregroundColor(.appTextPrimary)
                Spacer()
                if let power = measurement.powerInWatts {
                    Text("\(Int(power)) W")
                        .font(.headline)
                        .foregroundColor(.appAccent)
                }
            }
            
            HStack {
                Label {
                    Text(measurement.date, style: .date)
                } icon: {
                    Image(systemName: "calendar")
                }
                .font(.caption)
                .foregroundColor(.appTextSecondary)
                
                Spacer()
                
                Text("\(Int(measurement.weight)) kg")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
            
            if let velocity = measurement.velocity {
                Text("Velocity: \(String(format: "%.2f", velocity)) m/s")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
            
            if let height = measurement.height {
                Text("Height: \(String(format: "%.2f", height)) m")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
            
            if let time = measurement.time {
                Text("Time: \(String(format: "%.2f", time)) s")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
            
            if let reps = measurement.reps {
                Text("Reps: \(reps)")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
        }
        .padding(.vertical, 8)
    }
}

struct EmptyHistoryView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock.badge.questionmark")
                .font(.system(size: 64))
                .foregroundColor(.appTextSecondary)
            
            Text("No measurements found")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            Text("Start tracking your power output to see history here")
                .font(.subheadline)
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

#Preview {
    HistoryView()
}

