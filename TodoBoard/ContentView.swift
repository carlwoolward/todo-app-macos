//
//  ContentView.swift
//  TodoBoard
//
//  Created by Carl Woolward on 8/4/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var dataManager = DataManager()
    @State private var showingCategoriesSheet = false
    @State private var showingSettingsSheet = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HeaderView(
                boardName: $dataManager.state.boardName,
                onBoardNameChange: { dataManager.renameBoardIfNeeded($0) },
                onCategoriesPressed: { showingCategoriesSheet = true },
                onSettingsPressed: { showingSettingsSheet = true },
                onAddTask: { text, priority, categoryId, dueDate in
                    dataManager.addTask(text: text, priority: priority, categoryId: categoryId, dueDate: dueDate)
                },
                categories: dataManager.state.categories
            )
            
            Divider()
            
            // Board
            BoardView(dataManager: dataManager)
        }
        .frame(minWidth: 900, minHeight: 600)
        .sheet(isPresented: $showingCategoriesSheet) {
            CategoriesView(dataManager: dataManager)
        }
        .sheet(isPresented: $showingSettingsSheet) {
            SettingsView(config: dataManager.state.config) { newConfig in
                dataManager.updateConfig(newConfig)
            }
        }
    }
}

#Preview {
    ContentView()
        .frame(width: 1100, height: 650)
}
