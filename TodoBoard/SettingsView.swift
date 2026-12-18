//
//  SettingsView.swift
//  TodoBoard
//
//  Created by Carl Woolward on 8/4/26.
//

import SwiftUI

struct SettingsView: View {
    let config: AppConfig
    let onSave: (AppConfig) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var staleAfterDays: Int
    @State private var dueSoonDays: Int
    
    init(config: AppConfig, onSave: @escaping (AppConfig) -> Void) {
        self.config = config
        self.onSave = onSave
        _staleAfterDays = State(initialValue: config.staleAfterDays)
        _dueSoonDays = State(initialValue: config.dueSoonDays)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Settings")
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
            
            VStack(alignment: .leading, spacing: 20) {
                // Stale setting
                HStack(spacing: 8) {
                    Text("Flag stale after")
                    TextField("", value: $staleAfterDays, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 60)
                        .multilineTextAlignment(.center)
                    Text("days in column")
                }
                
                // Due soon setting
                HStack(spacing: 8) {
                    Text("Highlight due within")
                    TextField("", value: $dueSoonDays, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 60)
                        .multilineTextAlignment(.center)
                    Text("days")
                }
            }
            .padding(20)
            
            Divider()
            
            // Save button
            HStack {
                Spacer()
                Button("Save") {
                    save()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(20)
        }
        .frame(width: 400, height: 250)
    }
    
    private func save() {
        let validStale = max(1, staleAfterDays)
        let validSoon = max(0, dueSoonDays)
        
        let newConfig = AppConfig(
            staleAfterDays: validStale,
            dueSoonDays: validSoon
        )
        
        onSave(newConfig)
        dismiss()
    }
}
