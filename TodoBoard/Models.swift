//
//  Models.swift
//  TodoBoard
//
//  Created by Carl Woolward on 8/4/26.
//

import Foundation
import SwiftUI

// MARK: - Data Models

struct TodoColumn: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    
    init(id: String = UUID().uuidString, name: String) {
        self.id = id
        self.name = name
    }
}

struct TodoCategory: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var color: String
    
    init(id: String = UUID().uuidString, name: String, color: String) {
        self.id = id
        self.name = name
        self.color = color
    }
    
    var swiftUIColor: Color {
        Color(hex: color) ?? .gray
    }
}

struct TodoTask: Identifiable, Codable, Equatable {
    var id: String
    var text: String
    var priority: Priority
    var columnId: String
    var categoryId: String?
    var dueDate: String?
    var movedAt: String
    
    enum Priority: String, Codable, CaseIterable {
        case high
        case medium
        case low
        
        var displayName: String {
            rawValue.capitalized
        }
        
        var sortOrder: Int {
            switch self {
            case .high: return 0
            case .medium: return 1
            case .low: return 2
            }
        }
        
        var color: Color {
            switch self {
            case .high: return Color(hex: "#e74c3c") ?? .red
            case .medium: return Color(hex: "#f39c12") ?? .orange
            case .low: return Color(hex: "#27ae60") ?? .green
            }
        }
    }
    
    init(id: String = UUID().uuidString, text: String, priority: Priority, columnId: String, categoryId: String? = nil, dueDate: String? = nil, movedAt: String = ISO8601DateFormatter().string(from: Date())) {
        self.id = id
        self.text = text
        self.priority = priority
        self.columnId = columnId
        self.categoryId = categoryId
        self.dueDate = dueDate
        self.movedAt = movedAt
    }
}

struct AppConfig: Codable, Equatable {
    var staleAfterDays: Int
    var dueSoonDays: Int
    
    static let `default` = AppConfig(staleAfterDays: 3, dueSoonDays: 2)
}

struct BoardState: Codable {
    var boardName: String
    var columns: [TodoColumn]
    var categories: [TodoCategory]
    var tasks: [TodoTask]
    var config: AppConfig
    
    static let `default` = BoardState(
        boardName: "Todo Board",
        columns: [
            TodoColumn(id: "col-todo", name: "Todo"),
            TodoColumn(id: "col-in-progress", name: "In Progress"),
            TodoColumn(id: "col-done", name: "Done")
        ],
        categories: [],
        tasks: [],
        config: .default
    )
}

// MARK: - Task Alerts

enum TaskAlert {
    case stale
    case dueSoon
    case overdue
    
    var borderColor: Color {
        switch self {
        case .stale: return Color(hex: "#f39c12") ?? .orange
        case .dueSoon: return Color(hex: "#e67e22") ?? .orange
        case .overdue: return Color(hex: "#e74c3c") ?? .red
        }
    }
}

extension TodoTask {
    func getAlerts(config: AppConfig) -> Set<TaskAlert> {
        var alerts = Set<TaskAlert>()
        let today = Calendar.current.startOfDay(for: Date())
        
        // Check if stale
        if let movedAtDate = ISO8601DateFormatter().date(from: movedAt) {
            let movedDay = Calendar.current.startOfDay(for: movedAtDate)
            let days = Calendar.current.dateComponents([.day], from: movedDay, to: today).day ?? 0
            if days >= config.staleAfterDays {
                alerts.insert(.stale)
            }
        }
        
        // Check due date
        if let dueDateString = dueDate,
           let dueDate = dateFromString(dueDateString) {
            let dueDay = Calendar.current.startOfDay(for: dueDate)
            let days = Calendar.current.dateComponents([.day], from: today, to: dueDay).day ?? 0
            
            if days < 0 {
                alerts.insert(.overdue)
            } else if days <= config.dueSoonDays {
                alerts.insert(.dueSoon)
            }
        }
        
        return alerts
    }
    
    private func dateFromString(_ string: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: string)
    }
}

// MARK: - Color Extension

extension Color {
    init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            return nil
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    func blended(with overlay: Color, alpha: Double) -> Color {
        // Simple approximation for blending
        return overlay.opacity(alpha)
    }
}

// MARK: - Category Palette

let categoryPalette = [
    "#e74c3c", "#e67e22", "#f1c40f", "#2ecc71",
    "#3498db", "#9b59b6", "#1abc9c", "#95a5a6"
]
