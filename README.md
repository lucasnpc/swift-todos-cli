# Todos CLI

A command-line task management application built with Swift as part of the Udacity Swift Programming course.

## Project Overview

Todos CLI is a user-friendly command-line tool to manage your daily tasks. This project serves as a playground to explore the depth of Swift programming, focusing on object-oriented features, data persistence, and clean architecture.

At the heart of this application are tasks that you can add, mark as done or pending, and delete when no longer needed. The app demonstrates Swift's elegant syntax through the use of classes, structures, protocols, and arrays.

The project also explores data persistence through a flexible caching mechanism. Using the `Cache` protocol, the app supports two storage strategies:
- **InMemoryCache**: Temporary storage that keeps data during the session
- **JSONFileManagerCache**: Persistent storage that saves data to the file system

## Features

- Add new todos with custom titles
- List all todos with completion status
- Toggle completion status of existing todos
- Delete todos by index
- Persistent storage using JSON files
- Clean, emoji-enhanced CLI interface

## Requirements

- Swift 5.9 or later
- macOS 13.0 or later

## How to Run

### Running the App

```bash
swift run
```

### Running Tests

```bash
swift test
```

### Building the App

```bash
swift build
```

The compiled binary will be located at `.build/debug/TodosCLI`

## Usage

When you run the app, you'll be presented with a menu:

```
What would you like todo? (add, list, toggle, delete, exit):
```

Available commands:
- `add` or `a` - Add a new todo
- `list` or `l` - List all todos
- `toggle` or `t` - Toggle completion status of a todo
- `delete` or `d` - Delete a todo
- `exit` or `e` - Exit the application

## Project Structure

```
swift-todos-cli/
├── Package.swift          # Swift Package Manager configuration
├── Sources/
│   └── main.swift        # Main application code
└── Tests/
    └── TodosCLITests.swift # Unit tests
```

## Learning Objectives

This project helps develop skills in:
- Swift object-oriented programming (classes, structs, protocols)
- Protocol-oriented design
- File system operations with `FileManager`
- JSON encoding/decoding with `Codable`
- Command-line interface design
- Unit testing with XCTest
- Error handling and validation

## License

This project is part of the Udacity Swift Programming course.
