import Foundation

// * Create the `Todo` struct.
// * Ensure it has properties: id (UUID), title (String), and isCompleted (Bool).
struct Todo: Codable, CustomStringConvertible {
    let id: UUID
    var title: String
    var isCompleted: Bool

    init(id: UUID = UUID(), title: String, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
    }

    var description: String {
        let status = isCompleted ? "\u{2705}" : "\u{274C}"
        return "\(status) \(title)"
    }
}

// Create the `Cache` protocol that defines the following method signatures:
//  `func save(todos: [Todo]) -> Bool`: Persists the given todos.
//  `func load() -> [Todo]?`: Retrieves and returns the saved todos, or nil if none exist.
protocol Cache {
    func save(todos: [Todo]) -> Bool
    func load() -> [Todo]?
}

// `FileSystemCache`: This implementation should utilize the file system
// to persist and retrieve the list of todos.
// Utilize Swift's `FileManager` to handle file operations.
final class FileSystemCache: Cache {
    private let fileURL: URL

    init() {
        let fileManager = FileManager.default
        let documentsPath = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        self.fileURL = documentsPath.appendingPathComponent("todos.json")
    }

    func save(todos: [Todo]) -> Bool {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            let data = try encoder.encode(todos)
            try data.write(to: fileURL)
            return true
        } catch {
            print("\u{2757} Error saving todos: \(error.localizedDescription)")
            return false
        }
    }

    func load() -> [Todo]? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return nil
        }

        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            let todos = try decoder.decode([Todo].self, from: data)
            return todos
        } catch {
            print("\u{2757} Error loading todos: \(error.localizedDescription)")
            return nil
        }
    }
}

// `InMemoryCache`: : Keeps todos in an array or similar structure during the session.
// This won't retain todos across different app launches,
// but serves as a quick in-session cache.
final class InMemoryCache: Cache {
    private var storage: [Todo] = []

    func save(todos: [Todo]) -> Bool {
        storage = todos
        return true
    }

    func load() -> [Todo]? {
        return storage.isEmpty ? nil : storage
    }
}

// The `TodosManager` class should have:
// * A function `func listTodos()` to display all todos.
// * A function named `func add(_ title: String)` to insert a new todo.
// * A function named `func toggleCompletion(at index: Int)`
//   to alter the completion status of a specific todo using its index.
// * A function named `func delete(at index: Int)` to remove a todo using its index.
final class TodosManager {
    private var todos: [Todo] = []
    private let cache: Cache

    init(cache: Cache) {
        self.cache = cache
        // Carregar todos existentes ao inicializar
        if let loadedTodos = cache.load() {
            self.todos = loadedTodos
        }
    }

    func listTodos() {
        if todos.isEmpty {
            print("\u{1F4DD} No todos in the list!\n")
            return
        }

        print("\n\u{1F4DD} Todo List:")
        for (index, todo) in todos.enumerated() {
            print("\(index + 1). \(todo)")
        }
        print("")
    }

    func add(_ title: String) {
        let newTodo = Todo(title: title)
        todos.append(newTodo)
        _ = cache.save(todos: todos)
        print("\n\u{1F4CC} Todo added!\n")
    }

    func toggleCompletion(at index: Int) {
        guard index >= 0 && index < todos.count else {
            print("\u{2757} Invalid index!\n")
            return
        }

        todos[index].isCompleted.toggle()
        _ = cache.save(todos: todos)

        print("\n\u{1F504} Todo completion status toggled!\n")
    }

    func delete(at index: Int) {
        guard index >= 0 && index < todos.count else {
            print("\u{2757} Invalid index!\n")
            return
        }

        todos.remove(at: index)
        _ = cache.save(todos: todos)
        print("\n\u{1F5D1}\u{FE0F} Todo deleted!\n")
    }
}


// * The `App` class should have a `func run()` method, this method should perpetually
//   await user input and execute commands.
//  * Implement a `Command` enum to specify user commands. Include cases
//    such as `add`, `list`, `toggle`, `delete`, and `exit`.
//  * The enum should be nested inside the definition of the `App` class
final class App {
    private let todosManager: TodosManager

    enum Command {
        case add
        case list
        case toggle
        case delete
        case exit

        static func from(_ input: String) -> Command? {
            switch input.trimmingCharacters(in: .whitespaces).lowercased() {
            case "add", "a":
                return .add
            case "list", "l":
                return .list
            case "toggle", "t":
                return .toggle
            case "delete", "d":
                return .delete
            case "exit", "e":
                return .exit
            default:
                return nil
            }
        }
    }

    init(cache: Cache) {
        self.todosManager = TodosManager(cache: cache)
    }

    func run() {
        printWelcome()

        var shouldExit = false

        while !shouldExit {
            print("What would you like todo? (add, list, toggle, delete, exit): ", terminator: "")

            guard let input = readLine(), !input.isEmpty else {
                print("\u{2757} Empty command! Please try again.\n")
                continue
            }

            guard let command = Command.from(input) else {
                print("\u{2757} Invalid command!\n")
                continue
            }

            switch command {
            case .add:
                handleAdd()
            case .list:
                todosManager.listTodos()
            case .toggle:
                handleToggle()
            case .delete:
                handleDelete()
            case .exit:
                shouldExit = true
                print("\n\u{1F44B} Thanks for using Todo CLI! See you next time!\n")
            }
        }
    }

    private func printWelcome() {
        print("\n\u{1F31F} Welcome to Todo CLI \u{1F31F}\n\n")
    }

    private func handleAdd() {
        print("\nEnter todo title: ", terminator: "")
        guard let title = readLine(), !title.isEmpty else {
            print("\u{2757} Title cannot be empty!\n")
            return
        }
        todosManager.add(title)
    }

    private func handleToggle() {
        todosManager.listTodos()
        print("Enter the number of the todo to toggle: ", terminator: "")

        guard let input = readLine(),
              let number = Int(input) else {
            print("\u{2757} Invalid number!\n")
            return
        }

        todosManager.toggleCompletion(at: number - 1)
    }

    private func handleDelete() {
        todosManager.listTodos()
        print("Enter the number of the todo to delete: ", terminator: "")

        guard let input = readLine(),
              let number = Int(input) else {
            print("\u{2757} Invalid number!\n")
            return
        }

        todosManager.delete(at: number - 1)
    }
}


// TODO: Write code to set up and run the app.
@main
struct Main {
    static func main() {
        let cache = FileSystemCache()
        let app = App(cache: cache)
        app.run()
    }
}
