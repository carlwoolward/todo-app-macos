//
//  HeaderView.swift
//  TodoBoard
//
//  Created by Carl Woolward on 8/4/26.
//

import SwiftUI

struct HeaderView: View {
    @Binding var boardName: String
    let onBoardNameChange: (String) -> Void
    let onCategoriesPressed: () -> Void
    let onSettingsPressed: () -> Void
    let onAddTask: (String, TodoTask.Priority, String?, Date?) -> Void
    let categories: [TodoCategory]
    
    @State private var taskText = ""
    @State private var selectedPriority: TodoTask.Priority = .medium
    @State private var selectedCategoryId: String? = nil
    @State private var selectedDueDate: Date? = nil
    @State private var showDatePicker = false
    @FocusState private var isTaskFieldFocused: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            // Top row: Title and buttons
            HStack {
                TextField("Board Name", text: $boardName, onCommit: {
                    onBoardNameChange(boardName)
                })
                .textFieldStyle(.plain)
                .font(.title2.bold())
                .foregroundColor(.primary)
                
                Spacer()
                
                Button("Settings") {
                    onSettingsPressed()
                }
                .buttonStyle(.bordered)
                
                Button("Categories") {
                    onCategoriesPressed()
                }
                .buttonStyle(.bordered)
            }
            
            // Add task form
            HStack(spacing: 8) {
                TextField("What needs doing?", text: $taskText)
                    .textFieldStyle(.roundedBorder)
                    .focused($isTaskFieldFocused)
                    .onSubmit {
                        addTask()
                    }
                
                Picker("Priority", selection: $selectedPriority) {
                    ForEach(TodoTask.Priority.allCases, id: \.self) { priority in
                        Text(priority.displayName).tag(priority)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 120)
                
                Picker("Category", selection: $selectedCategoryId) {
                    Text("No category").tag(nil as String?)
                    ForEach(categories) { category in
                        HStack {
                            Circle()
                                .fill(category.swiftUIColor)
                                .frame(width: 8, height: 8)
                            Text(category.name)
                        }
                        .tag(category.id as String?)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 150)
                
                Button(selectedDueDate == nil ? "Due date" : formatDueDate(selectedDueDate!)) {
                    showDatePicker.toggle()
                }
                .buttonStyle(.bordered)
                .foregroundColor(selectedDueDate == nil ? .secondary : .primary)
                .popover(isPresented: $showDatePicker) {
                    VStack {
                        DatePicker(
                            "Due Date",
                            selection: Binding(
                                get: { selectedDueDate ?? Date() },
                                set: { selectedDueDate = $0 }
                            ),
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        
                        HStack {
                            Button("Clear") {
                                selectedDueDate = nil
                                showDatePicker = false
                            }
                            
                            Spacer()
                            
                            Button("Done") {
                                showDatePicker = false
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .padding()
                    }
                    .frame(width: 300)
                    .padding()
                }
                
                if selectedDueDate != nil {
                    Button {
                        selectedDueDate = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                
                Button("Add") {
                    addTask()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.return, modifiers: [])
            }
        }
        .padding(20)
        .background(Color(nsColor: .controlBackgroundColor))
    }
    
    private func addTask() {
        guard !taskText.isEmpty else { return }
        onAddTask(taskText, selectedPriority, selectedCategoryId, selectedDueDate)
        taskText = ""
        selectedDueDate = nil
        isTaskFieldFocused = true
    }
    
    private func formatDueDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        return "Due: " + formatter.string(from: date)
    }
}
