//
//  DataManager.swift
//  TodoBoard
//
//  Created by Carl Woolward on 8/4/26.
//

import Foundation
import Combine

@MainActor
class DataManager: ObservableObject {
    @Published var state: BoardState
    
    private let fileURL: URL
    
    init() {
        // Use Application Support directory
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appFolder = appSupport.appendingPathComponent("TodoBoard", isDirectory: true)
        try? FileManager.default.createDirectory(at: appFolder, withIntermediateDirectories: true)
        
        self.fileURL = appFolder.appendingPathComponent("tasks.json")
        self.state = Self.loadState(from: fileURL)
    }
    
    private static func loadState(from url: URL) -> BoardState {
        guard FileManager.default.fileExists(atPath: url.path),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(BoardState.self, from: data) else {
            return .default
        }
        return decoded
    }
    
    func save() {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(state)
            try data.write(to: fileURL)
        } catch {
            print("Failed to save: \(error)")
        }
    }
    
    // MARK: - Task Operations
    
    func addTask(text: String, priority: TodoTask.Priority, categoryId: String?, dueDate: Date?) {
        guard !text.isEmpty, !state.columns.isEmpty else { return }
        
        let dueDateString = dueDate.map { dateToString($0) }
        let task = TodoTask(
            text: text,
            priority: priority,
            columnId: state.columns[0].id,
            categoryId: categoryId,
            dueDate: dueDateString
        )
        state.tasks.append(task)
        save()
    }
    
    func deleteTask(_ taskId: String) {
        state.tasks.removeAll { $0.id == taskId }
        save()
    }
    
    func moveTask(_ taskId: String, to columnId: String) {
        guard let index = state.tasks.firstIndex(where: { $0.id == taskId }) else { return }
        state.tasks[index].columnId = columnId
        state.tasks[index].movedAt = ISO8601DateFormatter().string(from: Date())
        save()
    }
    
    func moveTaskToAdjacentColumn(_ taskId: String, direction: Int) {
        guard let task = state.tasks.first(where: { $0.id == taskId }),
              let currentIndex = state.columns.firstIndex(where: { $0.id == task.columnId }) else { return }
        
        let newIndex = currentIndex + direction
        guard newIndex >= 0 && newIndex < state.columns.count else { return }
        
        moveTask(taskId, to: state.columns[newIndex].id)
    }
    
    // MARK: - Column Operations
    
    func addColumn(name: String) {
        guard !name.isEmpty else { return }
        let column = TodoColumn(name: name)
        state.columns.append(column)
        save()
    }
    
    func renameColumn(_ columnId: String, newName: String) {
        guard let index = state.columns.firstIndex(where: { $0.id == columnId }),
              !newName.isEmpty else { return }
        state.columns[index].name = newName
        save()
    }
    
    func deleteColumn(_ columnId: String) {
        // Check if column has tasks
        let hasTasks = state.tasks.contains { $0.columnId == columnId }
        guard !hasTasks else { return }
        
        state.columns.removeAll { $0.id == columnId }
        save()
    }
    
    // MARK: - Category Operations
    
    func addCategory(name: String, color: String) {
        guard !name.isEmpty else { return }
        let category = TodoCategory(name: name, color: color)
        state.categories.append(category)
        save()
    }
    
    func deleteCategory(_ categoryId: String) {
        state.categories.removeAll { $0.id == categoryId }
        // Clear category references from tasks
        for index in state.tasks.indices {
            if state.tasks[index].categoryId == categoryId {
                state.tasks[index].categoryId = nil
            }
        }
        save()
    }
    
    // MARK: - Board Operations
    
    func renameBoardIfNeeded(_ newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed != state.boardName else { return }
        state.boardName = trimmed
        save()
    }
    
    func updateConfig(_ config: AppConfig) {
        state.config = config
        save()
    }
    
    // MARK: - Helper
    
    func tasksForColumn(_ columnId: String) -> [TodoTask] {
        state.tasks
            .filter { $0.columnId == columnId }
            .sorted { $0.priority.sortOrder < $1.priority.sortOrder }
    }
    
    func category(for categoryId: String?) -> TodoCategory? {
        guard let categoryId = categoryId else { return nil }
        return state.categories.first { $0.id == categoryId }
    }
    
    private func dateToString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
