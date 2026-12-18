//
//  BoardView.swift
//  TodoBoard
//
//  Created by Carl Woolward on 8/4/26.
//

import SwiftUI
import UniformTypeIdentifiers

struct BoardView: View {
    @ObservedObject var dataManager: DataManager
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: true) {
            HStack(alignment: .top, spacing: 16) {
                ForEach(dataManager.state.columns) { column in
                    ColumnView(
                        column: column,
                        tasks: dataManager.tasksForColumn(column.id),
                        config: dataManager.state.config,
                        onDeleteTask: { dataManager.deleteTask($0) },
                        onMoveTask: { taskId, direction in
                            dataManager.moveTaskToAdjacentColumn(taskId, direction: direction)
                        },
                        onRenameColumn: { dataManager.renameColumn(column.id, newName: $0) },
                        onDeleteColumn: { dataManager.deleteColumn(column.id) },
                        category: { dataManager.category(for: $0) },
                        onDropTask: { taskId in
                            dataManager.moveTask(taskId, to: column.id)
                        }
                    )
                }
                
                // Add Column button
                AddColumnButton {
                    showAddColumnDialog()
                }
            }
            .padding(16)
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }
    
    private func showAddColumnDialog() {
        let alert = NSAlert()
        alert.messageText = "Add Column"
        alert.informativeText = "Column name:"
        alert.alertStyle = .informational
        alert.addButton(withTitle: "Add")
        alert.addButton(withTitle: "Cancel")
        
        let textField = NSTextField(frame: NSRect(x: 0, y: 0, width: 200, height: 24))
        textField.placeholderString = "Enter column name"
        alert.accessoryView = textField
        
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            let name = textField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if !name.isEmpty {
                dataManager.addColumn(name: name)
            }
        }
    }
}

struct ColumnView: View {
    let column: TodoColumn
    let tasks: [TodoTask]
    let config: AppConfig
    let onDeleteTask: (String) -> Void
    let onMoveTask: (String, Int) -> Void
    let onRenameColumn: (String) -> Void
    let onDeleteColumn: () -> Void
    let category: (String?) -> TodoCategory?
    let onDropTask: (String) -> Void
    
    @State private var isDragOver = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Column header
            HStack {
                Text(column.name.uppercased())
                    .font(.caption.bold())
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Menu {
                    Button("Rename") {
                        showRenameDialog()
                    }
                    
                    Button("Delete", role: .destructive) {
                        if tasks.isEmpty {
                            onDeleteColumn()
                        } else {
                            let alert = NSAlert()
                            alert.messageText = "Column not empty"
                            alert.informativeText = "Move or delete the tasks in this column before deleting it."
                            alert.alertStyle = .warning
                            alert.addButton(withTitle: "OK")
                            alert.runModal()
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundColor(.secondary)
                }
                .menuStyle(.borderlessButton)
                .frame(width: 20, height: 20)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            
            // Tasks
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(tasks) { task in
                        TaskCardView(
                            task: task,
                            config: config,
                            category: category(task.categoryId),
                            canMoveLeft: dataManager.state.columns.first?.id != column.id,
                            canMoveRight: dataManager.state.columns.last?.id != column.id,
                            onDelete: { onDeleteTask(task.id) },
                            onMoveLeft: { onMoveTask(task.id, -1) },
                            onMoveRight: { onMoveTask(task.id, 1) }
                        )
                        .onDrag {
                            NSItemProvider(object: task.id as NSString)
                        }
                    }
                }
                .padding(8)
            }
            .frame(minHeight: 100)
        }
        .frame(width: 280)
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isDragOver ? Color.accentColor : Color.clear, lineWidth: 2)
        )
        .onDrop(of: [.text], isTargeted: $isDragOver) { providers in
            guard let provider = providers.first else { return false }
            
            provider.loadObject(ofClass: NSString.self) { item, _ in
                if let taskId = item as? String {
                    DispatchQueue.main.async {
                        onDropTask(taskId)
                    }
                }
            }
            return true
        }
    }
    
    private var dataManager: DataManager {
        // Access through environment or parent
        DataManager()
    }
    
    private func showRenameDialog() {
        let alert = NSAlert()
        alert.messageText = "Rename Column"
        alert.informativeText = "Column name:"
        alert.alertStyle = .informational
        alert.addButton(withTitle: "Rename")
        alert.addButton(withTitle: "Cancel")
        
        let textField = NSTextField(frame: NSRect(x: 0, y: 0, width: 200, height: 24))
        textField.stringValue = column.name
        alert.accessoryView = textField
        
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            let name = textField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if !name.isEmpty {
                onRenameColumn(name)
            }
        }
    }
}

struct AddColumnButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                Image(systemName: "plus")
                    .font(.title2)
                Text("Add column")
                    .font(.subheadline)
            }
            .frame(width: 240, height: 120)
            .foregroundColor(.secondary)
        }
        .buttonStyle(.plain)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.secondary.opacity(0.3), style: StrokeStyle(lineWidth: 2, dash: [5]))
        )
        .cornerRadius(8)
    }
}
