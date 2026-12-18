# Todo Board - macOS

A native macOS Kanban-style todo app built with SwiftUI.

![macOS](https://img.shields.io/badge/macOS-13.0+-blue.svg)
![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)
![SwiftUI](https://img.shields.io/badge/SwiftUI-✓-green.svg)

## Features

- **User-defined columns** — Start with Todo / In Progress / Done, add more, rename, or delete (deletion is blocked while a column has tasks)
- **Color-coded categories** — Define your own categories, each with a name and a color from an 8-swatch palette; assign one to a task when you create it
- **Three priorities** — High / Medium / Low; cards sort high → low within each column
- **Drag-and-drop** — Native macOS drag-and-drop between columns
- **Due dates** — Set due dates with visual indicators for overdue and due-soon tasks
- **Stale detection** — Configurable alerts for tasks that haven't moved in a while
- **Dark mode support** — Automatically adapts to system appearance

## Screenshots

*(Add screenshots here after running the app)*

## Requirements

- macOS 13.0 or later
- Xcode 15.0 or later
- Swift 5.9 or later

## Installation

### Option 1: Build from Source

1. Clone this repository:
   ```bash
   git clone https://github.com/carlwoolward/todo-app-macos.git
   cd todo-app-macos
   ```

2. Open `TodoBoard.xcodeproj` in Xcode

3. Build and run (⌘R)

### Option 2: Build Release App

1. In Xcode, select **Product → Archive**
2. Click **Distribute App → Copy App**
3. Export and move the `.app` to your Applications folder

## Usage

### Adding Tasks
- Enter task description in the header
- Select priority (High/Medium/Low)
- Optionally assign a category and due date
- Click "Add" or press Return

### Managing Columns
- Click the menu (•••) on any column to rename or delete
- Click "+ Add column" to create new columns
- Drag columns to reorder them

### Moving Tasks
- **Drag and drop** tasks between columns
- Or use the **← →** arrow buttons on each task card

### Categories
- Click "Categories" button to manage color-coded labels
- Choose from 8 colors
- Assign categories when creating or editing tasks

### Settings
- Click "Settings" to configure:
  - How many days before a task is marked as stale
  - How many days before due date to show warning

## Data Storage

All data is stored locally in:
```
~/Library/Application Support/TodoBoard/tasks.json
```

The data format is JSON and compatible with the original Python/web version of this app.

## Architecture

The app follows SwiftUI best practices:

- **Models.swift** — Data structures (Task, Column, Category, Config)
- **DataManager.swift** — State management and persistence
- **ContentView.swift** — Main app view
- **HeaderView.swift** — Top bar with add task form
- **BoardView.swift** — Kanban board with columns
- **TaskCardView.swift** — Individual task cards
- **CategoriesView.swift** — Category management
- **SettingsView.swift** — Configuration panel

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - feel free to use this for personal or commercial projects.

## Credits

Originally inspired by a Python/tkinter todo app, completely rebuilt as a native macOS application.

## Author

Carl Woolward - 2026
