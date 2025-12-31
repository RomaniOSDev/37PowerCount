//
//  GoalsView.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import SwiftUI

struct GoalsView: View {
    @StateObject private var viewModel = GoalsViewModel()
    @State private var showingNewGoal = false
    @State private var selectedGoal: PowerGoal?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Active Goals
                    if !viewModel.activeGoals.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Active Goals")
                                .font(.headline)
                                .foregroundColor(.appTextPrimary)
                            
                            ForEach(viewModel.activeGoals) { goal in
                                GoalCard(goal: goal, viewModel: viewModel)
                            }
                        }
                    }
                    
                    // Completed Goals
                    if !viewModel.completedGoals.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Completed Goals")
                                .font(.headline)
                                .foregroundColor(.appTextPrimary)
                            
                            ForEach(viewModel.completedGoals) { goal in
                                CompletedGoalCard(goal: goal, viewModel: viewModel)
                            }
                        }
                    }
                    
                    // Empty State
                    if viewModel.goals.isEmpty {
                        EmptyGoalsView()
                    }
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("Goals")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingNewGoal = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewGoal) {
                NewGoalView(viewModel: viewModel)
            }
            .onAppear {
                viewModel.checkAndCompleteGoals()
            }
        }
    }
}

struct GoalCard: View {
    let goal: PowerGoal
    @ObservedObject var viewModel: GoalsViewModel
    
    var progress: Double {
        viewModel.getProgress(for: goal)
    }
    
    var currentPower: Double? {
        viewModel.getCurrentPower(for: goal)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(goal.exercise.rawValue)
                    .font(.headline)
                    .foregroundColor(.appTextPrimary)
                Spacer()
                if goal.isOverdue {
                    Text("Overdue")
                        .font(.caption)
                        .foregroundColor(.appNegative)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.appNegative.opacity(0.2))
                        .cornerRadius(8)
                }
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    if let current = currentPower {
                        Text("Current: \(Int(current)) W")
                            .font(.subheadline)
                            .foregroundColor(.appTextSecondary)
                    } else {
                        Text("No measurements yet")
                            .font(.subheadline)
                            .foregroundColor(.appTextSecondary)
                    }
                    
                    Text("Target: \(Int(goal.targetPower)) W")
                        .font(.subheadline)
                        .foregroundColor(.appTextSecondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(Int(progress * 100))%")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.appAccent)
                    
                    Text("\(goal.daysRemaining) days left")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                }
            }
            
            // Progress Bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.appElementBackground)
                        .frame(height: 8)
                        .cornerRadius(4)
                    
                    Rectangle()
                        .fill(Color.appAccent)
                        .frame(width: geometry.size.width * progress, height: 8)
                        .cornerRadius(4)
                }
            }
            .frame(height: 8)
            
            Text("Due: \(goal.targetDate, style: .date)")
                .font(.caption)
                .foregroundColor(.appTextSecondary)
        }
        .padding()
        .background(Color.appElementBackground)
        .cornerRadius(12)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                viewModel.deleteGoal(goal)
            } label: {
                Label("Delete", systemImage: "trash")
            }
            
            Button {
                viewModel.completeGoal(goal)
            } label: {
                Label("Complete", systemImage: "checkmark")
            }
            .tint(.appPositive)
        }
    }
}

struct CompletedGoalCard: View {
    let goal: PowerGoal
    @ObservedObject var viewModel: GoalsViewModel
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(goal.exercise.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.appTextPrimary)
                
                Text("Target: \(Int(goal.targetPower)) W")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
                
                if let completedDate = goal.completedDate {
                    Text("Completed: \(completedDate, style: .date)")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                }
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.appPositive)
                .font(.title2)
        }
        .padding()
        .background(Color.appElementBackground.opacity(0.5))
        .cornerRadius(12)
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                viewModel.deleteGoal(goal)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

struct NewGoalView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: GoalsViewModel
    
    @State private var selectedExercise: ExerciseType = .squat
    @State private var targetPower: String = ""
    @State private var targetDate: Date = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
    @State private var notes: String = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Exercise")) {
                    Picker("Exercise", selection: $selectedExercise) {
                        ForEach(ExerciseType.allCases, id: \.self) { exercise in
                            Text(exercise.rawValue).tag(exercise)
                        }
                    }
                }
                
                Section(header: Text("Target Power")) {
                    HStack {
                        TextField("Power (W)", text: $targetPower)
                            .keyboardType(.decimalPad)
                        Text("W")
                            .foregroundColor(.appTextSecondary)
                    }
                }
                
                Section(header: Text("Target Date")) {
                    DatePicker("Date", selection: $targetDate, displayedComponents: .date)
                }
                
                Section(header: Text("Notes")) {
                    TextField("Add notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("New Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        if let power = Double(targetPower), power > 0 {
                            viewModel.addGoal(
                                exercise: selectedExercise,
                                targetPower: power,
                                targetDate: targetDate,
                                notes: notes.isEmpty ? nil : notes
                            )
                            dismiss()
                        }
                    }
                    .disabled(targetPower.isEmpty || Double(targetPower) == nil)
                }
            }
        }
    }
}

struct EmptyGoalsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "target")
                .font(.system(size: 64))
                .foregroundColor(.appTextSecondary)
            
            Text("No goals yet")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            Text("Set a goal to track your power progress")
                .font(.subheadline)
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
}

#Preview {
    GoalsView()
}


