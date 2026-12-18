//
//  TaskCardView.swift
//  TodoBoard
//
//  Created by Carl Woolward on 8/4/26.
//

import SwiftUI

struct TaskCardView: View {
    let task: TodoTask
    let config: AppConfig
    let category: TodoCategory?
    let canMoveLeft: Bool
    let canMoveRight: Bool
    let onDelete: () -> Void
    let onMoveLeft: () -> Void
    let onMoveRight: () -> Void
    
    private var alerts: Set<TaskAlert> {
        task.getAlerts(config: config)
    }
    
    private var cardBackground: Color {
        if let category = category {
            return category.swiftUIColor.opacity(0.33)
        }
        return Color(nsColor: .controlBackgroundColor)
    }
    
    private var borderColor: Color? {
        if alerts.contains(.overdue) {
            return TaskAlert.overdue.borderColor
        } else if alerts.contains(.dueSoon) {
            return TaskAlert.dueSoon.borderColor
        } else if alerts.contains(.stale) {
            return TaskAlert.stale.borderColor
        }
        return nil
    }
    
    var body: some View {
        HStack(spacing: 0) {
            // Priority stripe
            Rectangle()
                .fill(task.priority.color)
                .frame(width: 4)
            
            VStack(alignment: .leading, spacing: 8) {
                // Top: Text and badges
                HStack(alignment: .top) {
                    Text(task.text)
                        .font(.system(size: 13))
                        .foregroundColor(.primary)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(task.priority.rawValue.uppercased())
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(task.priority.color)
                        
                        if let category = category {
                            Text(category.name)
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(Color(nsColor: .windowBackgroundColor))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(category.swiftUIColor)
                                .cornerRadius(3)
                        }
                    }
                }
                
                // Bottom: Actions and due date
                HStack {
                    if canMoveLeft {
                        Button {
                            onMoveLeft()
                        } label: {
                            Image(systemName: "arrow.left")
                                .font(.system(size: 11))
                        }
                        .buttonStyle(.plain)
                        .foregroundColor(.secondary)
                    }
                    
                    if canMoveRight {
                        Button {
                            onMoveRight()
                        } label: {
                            Image(systemName: "arrow.right")
                                .font(.system(size: 11))
                        }
                        .buttonStyle(.plain)
                        .foregroundColor(.secondary)
                    }
                    
                    if let dueDate = task.dueDate {
                        Text("Due " + formatDueDate(dueDate))
                            .font(.system(size: 9))
                            .foregroundColor(dueDateColor)
                            .padding(.leading, 4)
                    }
                    
                    Spacer()
                    
                    Button {
                        onDelete()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.secondary)
                }
            }
            .padding(10)
        }
        .background(cardBackground)
        .cornerRadius(6)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(borderColor ?? Color.clear, lineWidth: 2)
        )
    }
    
    private var dueDateColor: Color {
        if alerts.contains(.overdue) {
            return TaskAlert.overdue.borderColor
        } else if alerts.contains(.dueSoon) {
            return TaskAlert.dueSoon.borderColor
        }
        return .secondary
    }
    
    private func formatDueDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: dateString) else { return dateString }
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "d MMM"
        return outputFormatter.string(from: date)
    }
}
