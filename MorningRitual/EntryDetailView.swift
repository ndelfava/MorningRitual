//
//  EntryDetailView.swift
//  MorningRitual
//
//  Created by Nathan  Del Fava on 2025/12/28.
//
import SwiftUI

struct EntryDetailView: View {
    let entry: DailyEntry
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            header

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    reflectionSection
                    taskSection
                }
                .padding(.horizontal)
            }
        }
        .frame(width: 520, height: 600)
        .padding(.top)
    }

    // MARK: - Header

    var header: some View {
        HStack {
            Text(entry.dateString)
                .font(.title2)
                .fontWeight(.bold)

            Spacer()

            Button("Done") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.horizontal)
    }

    // MARK: - Reflection

    var reflectionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Reflection")
                .font(.headline)

            Text(entry.reflection.isEmpty ? "No reflection written." : entry.reflection)
                .font(.body)
                .foregroundColor(entry.reflection.isEmpty ? .secondary : .primary)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.ultraThinMaterial)
                .cornerRadius(12)
        }
    }

    // MARK: - Tasks

    var taskSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tasks")
                .font(.headline)

            taskGroup(title: "Completed", tasks: entry.completedTasks, icon: "checkmark.circle.fill", color: .green)
            taskGroup(title: "Not Completed", tasks: entry.pendingTasks, icon: "circle", color: .orange)
        }
    }

    func taskGroup(title: String, tasks: [String], icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(color)

            if tasks.isEmpty {
                Text("None")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                ForEach(tasks, id: \.self) { task in
                    HStack(spacing: 8) {
                        Image(systemName: icon)
                        Text(task)
                    }
                    .font(.body)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial.opacity(0.6))
        .cornerRadius(12)
    }
}
