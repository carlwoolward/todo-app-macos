//
//  CategoriesView.swift
//  TodoBoard
//
//  Created by Carl Woolward on 8/4/26.
//

import SwiftUI

struct CategoriesView: View {
    @ObservedObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var newCategoryName = ""
    @State private var selectedColor = categoryPalette[0]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Categories")
                    .font(.title2.bold())
                
                Spacer()
                
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                        .font(.title2)
                }
                .buttonStyle(.plain)
            }
            .padding(20)
            
            Divider()
            
            // Categories list
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    if dataManager.state.categories.isEmpty {
                        Text("No categories yet.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .italic()
                            .padding()
                    } else {
                        ForEach(dataManager.state.categories) { category in
                            CategoryRow(category: category) {
                                dataManager.deleteCategory(category.id)
                            }
                        }
                    }
                }
                .padding()
            }
            .frame(maxHeight: 240)
            
            Divider()
            
            // Add category form
            VStack(alignment: .leading, spacing: 12) {
                Text("New category")
                    .font(.caption.bold())
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                
                TextField("Category name", text: $newCategoryName)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit {
                        addCategory()
                    }
                
                // Color palette
                HStack(spacing: 6) {
                    ForEach(categoryPalette, id: \.self) { colorHex in
                        ColorSwatchButton(
                            color: colorHex,
                            isSelected: selectedColor == colorHex
                        ) {
                            selectedColor = colorHex
                        }
                    }
                }
                
                HStack {
                    Spacer()
                    Button("Add category") {
                        addCategory()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(20)
        }
        .frame(width: 440, height: 500)
    }
    
    private func addCategory() {
        let name = newCategoryName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        
        dataManager.addCategory(name: name, color: selectedColor)
        newCategoryName = ""
    }
}

struct CategoryRow: View {
    let category: TodoCategory
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 4)
                .fill(category.swiftUIColor)
                .frame(width: 18, height: 18)
            
            Text(category.name)
                .font(.system(size: 13))
            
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
        .padding(.vertical, 4)
    }
}

struct ColorSwatchButton: View {
    let color: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(hex: color) ?? .gray)
                .frame(width: 24, height: 24)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(isSelected ? Color.primary : Color.clear, lineWidth: 2)
                )
        }
        .buttonStyle(.plain)
    }
}
