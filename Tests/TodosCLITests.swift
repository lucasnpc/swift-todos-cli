import XCTest
import Foundation
@testable import TodosCLI

// MARK: - Todo Struct Tests
final class TodoTests: XCTestCase {

    func testTodoStringRepresentationWhenIncomplete() {
        let todo = Todo(title: "Incomplete Todo", isCompleted: false)
        let description = todo.description

        XCTAssertTrue(description.contains("❌"))
        XCTAssertTrue(description.contains("Incomplete Todo"))
    }

    func testTodoStringRepresentationWhenCompleted() {
        let todo = Todo(title: "Completed Todo", isCompleted: true)
        let description = todo.description

        XCTAssertTrue(description.contains("✅"))
        XCTAssertTrue(description.contains("Completed Todo"))
    }
}

// MARK: - TodoManager Tests
final class TodoManagerTests: XCTestCase {

    func testAddTodo() {
        let cache = InMemoryCache()
        let manager = TodoManager(cache: cache)

        manager.addTodo(with: "New Todo")

        let todos = cache.load()
        XCTAssertEqual(todos?.count, 1)
        XCTAssertEqual(todos?.first?.title, "New Todo")
        XCTAssertFalse(todos?.first?.isCompleted ?? true)
    }

    func testToggleCompletion() {
        let cache = InMemoryCache()
        let manager = TodoManager(cache: cache)

        manager.addTodo(with: "Todo to Toggle")
        manager.toggleCompletion(forTodoAtIndex: 0)

        let todos = cache.load()
        XCTAssertTrue(todos?.first?.isCompleted ?? false)

        manager.toggleCompletion(forTodoAtIndex: 0)
        let todosAfterSecondToggle = cache.load()
        XCTAssertFalse(todosAfterSecondToggle?.first?.isCompleted ?? true)
    }

    func testDeleteTodo() {
        let cache = InMemoryCache()
        let manager = TodoManager(cache: cache)

        manager.addTodo(with: "Todo 1")
        manager.addTodo(with: "Todo 2")
        manager.deleteTodo(atIndex: 0)

        let todos = cache.load()
        XCTAssertEqual(todos?.count, 1)
        XCTAssertEqual(todos?.first?.title, "Todo 2")
    }
}

// MARK: - InMemoryCache Tests
final class InMemoryCacheTests: XCTestCase {

    func testSaveAndLoad() {
        let cache = InMemoryCache()
        let todos = [
            Todo(title: "Todo 1"),
            Todo(title: "Todo 2")
        ]

        cache.save(todos: todos)
        let loadedTodos = cache.load()

        XCTAssertEqual(loadedTodos?.count, 2)
        XCTAssertEqual(loadedTodos?[0].title, "Todo 1")
        XCTAssertEqual(loadedTodos?[1].title, "Todo 2")
    }
}

// MARK: - JSONFileManagerCache Tests
final class JSONFileManagerCacheTests: XCTestCase {

    var fileURL: URL!

    override func setUp() {
        super.setUp()
        let fileManager = FileManager.default
        let documentsPath = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        fileURL = documentsPath.appendingPathComponent("todos.json")
    }

    override func tearDown() {
        if FileManager.default.fileExists(atPath: fileURL.path) {
            try? FileManager.default.removeItem(at: fileURL)
        }
        super.tearDown()
    }

    func testSaveAndLoad() {
        let cache = JSONFileManagerCache()
        let todos = [
            Todo(title: "Persistent Todo 1"),
            Todo(title: "Persistent Todo 2", isCompleted: true)
        ]

        cache.save(todos: todos)
        let loadedTodos = cache.load()

        XCTAssertEqual(loadedTodos?.count, 2)
        XCTAssertEqual(loadedTodos?[0].title, "Persistent Todo 1")
        XCTAssertFalse(loadedTodos?[0].isCompleted ?? true)
        XCTAssertEqual(loadedTodos?[1].title, "Persistent Todo 2")
        XCTAssertTrue(loadedTodos?[1].isCompleted ?? false)
    }
}
