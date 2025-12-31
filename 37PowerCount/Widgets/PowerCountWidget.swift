//
//  PowerCountWidget.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//
//  NOTE: This file is a template for Widget Extension
//  To use widgets, you need to:
//  1. Add a Widget Extension target in Xcode
//  2. Move this file to the Widget Extension target
//  3. Import WidgetKit framework
//  4. Configure widget in Info.plist

import SwiftUI
import WidgetKit

// MARK: - Widget Configuration
struct PowerCountWidget: Widget {
    let kind: String = "PowerCountWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PowerCountTimelineProvider()) { entry in
            PowerCountWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Power Count")
        .description("View your peak power and active goals")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Timeline Provider
struct PowerCountTimelineProvider: TimelineProvider {
    typealias Entry = PowerCountEntry
    
    func placeholder(in context: Context) -> PowerCountEntry {
        PowerCountEntry(
            date: Date(),
            peakPower: 2450,
            powerClassification: .intermediate,
            activeGoalsCount: 2,
            nextGoalProgress: 0.65
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (PowerCountEntry) -> Void) {
        let entry = createEntry()
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<PowerCountEntry>) -> Void) {
        let entry = createEntry()
        let timeline = Timeline(entries: [entry], policy: .atEnd)
        completion(timeline)
    }
    
    private func createEntry() -> PowerCountEntry {
        let dataManager = DataManager.shared
        let peakPower = dataManager.measurements.compactMap { $0.powerInWatts }.max() ?? 0
        let profile = dataManager.profile
        let classification = profile.powerClassification
        let activeGoals = dataManager.goals.filter { !$0.isCompleted }
        let nextGoalProgress = activeGoals.first.map { goal in
            let currentPower = dataManager.measurements
                .filter { $0.exercise == goal.exercise }
                .compactMap { $0.powerInWatts }
                .max() ?? 0
            return min(currentPower / goal.targetPower, 1.0)
        } ?? 0.0
        
        return PowerCountEntry(
            date: Date(),
            peakPower: peakPower,
            powerClassification: classification,
            activeGoalsCount: activeGoals.count,
            nextGoalProgress: nextGoalProgress
        )
    }
}

// MARK: - Entry Model
struct PowerCountEntry: TimelineEntry {
    let date: Date
    let peakPower: Double
    let powerClassification: PowerClass
    let activeGoalsCount: Int
    let nextGoalProgress: Double
}

// MARK: - Widget View
struct PowerCountWidgetEntryView: View {
    var entry: PowerCountTimelineProvider.Entry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Small Widget
struct SmallWidgetView: View {
    let entry: PowerCountEntry
    
    var body: some View {
        VStack(spacing: 8) {
            Text("Peak Power")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("\(Int(entry.peakPower)) W")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color(hex: "FF3C00"))
            
            HStack {
                Circle()
                    .fill(entry.powerClassification.color)
                    .frame(width: 8, height: 8)
                Text(entry.powerClassification.rawValue)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: "FFFFFF"))
    }
}

// MARK: - Medium Widget
struct MediumWidgetView: View {
    let entry: PowerCountEntry
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Peak Power")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("\(Int(entry.peakPower)) W")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(Color(hex: "FF3C00"))
                
                HStack {
                    Circle()
                        .fill(entry.powerClassification.color)
                        .frame(width: 8, height: 8)
                    Text(entry.powerClassification.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 8) {
                Text("Active Goals")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("\(entry.activeGoalsCount)")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(Color(hex: "FF3C00"))
                
                if entry.nextGoalProgress > 0 {
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(height: 6)
                                .cornerRadius(3)
                            
                            Rectangle()
                                .fill(Color(hex: "FF3C00"))
                                .frame(width: geometry.size.width * entry.nextGoalProgress, height: 6)
                                .cornerRadius(3)
                        }
                    }
                    .frame(height: 6)
                    .frame(width: 60)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: "FFFFFF"))
    }
}

// MARK: - Preview
struct PowerCountWidget_Previews: PreviewProvider {
    static var previews: some View {
        PowerCountWidgetEntryView(entry: PowerCountEntry(
            date: Date(),
            peakPower: 2450,
            powerClassification: .intermediate,
            activeGoalsCount: 2,
            nextGoalProgress: 0.65
        ))
        .previewContext(WidgetPreviewContext(family: .systemSmall))
        
        PowerCountWidgetEntryView(entry: PowerCountEntry(
            date: Date(),
            peakPower: 2450,
            powerClassification: .intermediate,
            activeGoalsCount: 2,
            nextGoalProgress: 0.65
        ))
        .previewContext(WidgetPreviewContext(family: .systemMedium))
    }
}


