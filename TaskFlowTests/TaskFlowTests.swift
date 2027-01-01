import SwiftData
import XCTest
@testable import TaskFlow

@MainActor
final class TaskFlowStoreTests: XCTestCase {
    func testCreateBoardCreatesDefaultColumnsAndActivity() throws {
        let container = try makeContainer()
        let store = TaskFlowStore(
            context: ModelContext(container),
            userID: "test-user",
            defaults: isolatedDefaults(),
            seedSampleData: false
        )
        try store.refresh()

        let board = try store.createBoard(name: "Sprint")

        XCTAssertEqual(board.name, "Sprint")
        XCTAssertEqual(store.columns(for: board.id).map(\.name), ["To do", "In progress", "Done"])
        XCTAssertEqual(store.activities.first?.title, "Board created")
    }

    func testCardCanMoveBetweenColumnsAndPreservesOrder() throws {
        let container = try makeContainer()
        let store = TaskFlowStore(
            context: ModelContext(container),
            userID: "test-user",
            defaults: isolatedDefaults(),
            seedSampleData: false
        )
        try store.refresh()
        let board = try store.createBoard(name: "Sprint")
        let columns = store.columns(for: board.id)
        let first = try store.createCard(boardID: board.id, columnID: columns[0].id, title: "First")
        let second = try store.createCard(boardID: board.id, columnID: columns[0].id, title: "Second")

        try store.moveCard(second.id, toColumnID: columns[1].id)

        XCTAssertEqual(store.cards(for: columns[0].id).map(\.title), ["First"])
        XCTAssertEqual(store.cards(for: columns[1].id).map(\.title), ["Second"])
        XCTAssertEqual(store.cards(for: columns[1].id).first?.order, 0)
        XCTAssertEqual(store.card(withID: first.id)?.columnID, columns[0].id)
    }

    func testCardCanBeInsertedBeforeAnotherCard() throws {
        let container = try makeContainer()
        let store = TaskFlowStore(
            context: ModelContext(container),
            userID: "test-user",
            defaults: isolatedDefaults(),
            seedSampleData: false
        )
        try store.refresh()
        let board = try store.createBoard(name: "Sprint")
        let column = store.columns(for: board.id)[0]
        let first = try store.createCard(boardID: board.id, columnID: column.id, title: "First")
        let second = try store.createCard(boardID: board.id, columnID: column.id, title: "Second")
        let third = try store.createCard(boardID: board.id, columnID: column.id, title: "Third")

        try store.moveCard(third.id, toColumnID: column.id, before: first.id)

        XCTAssertEqual(store.cards(for: column.id).map(\.id), [third.id, first.id, second.id])
    }

    func testLastColumnCannotBeDeleted() throws {
        let container = try makeContainer()
        let store = TaskFlowStore(
            context: ModelContext(container),
            userID: "test-user",
            defaults: isolatedDefaults(),
            seedSampleData: false
        )
        try store.refresh()
        let board = try store.createBoard(name: "Sprint")
        let columns = store.columns(for: board.id)
        try store.deleteColumn(columns[0].id)
        try store.deleteColumn(columns[1].id)

        XCTAssertThrowsError(try store.deleteColumn(columns[2].id)) { error in
            XCTAssertEqual(error as? TaskFlowError, .lastColumn)
        }
    }

    func testCompletionTrendCountsCompletedCard() throws {
        let container = try makeContainer()
        let store = TaskFlowStore(
            context: ModelContext(container),
            userID: "test-user",
            defaults: isolatedDefaults(),
            seedSampleData: false
        )
        try store.refresh()
        let board = try store.createBoard(name: "Sprint")
        let column = store.columns(for: board.id)[0]
        let card = try store.createCard(boardID: board.id, columnID: column.id, title: "Complete me")
        try store.setCompletion(true, for: card.id)

        let today = try XCTUnwrap(store.completions(inLast: 1).first)
        XCTAssertEqual(today.completed, 1)
        XCTAssertEqual(today.remaining, 0)
    }

    func testViewerCannotModifyBoard() throws {
        let container = try makeContainer()
        let store = TaskFlowStore(
            context: ModelContext(container),
            userID: "viewer",
            role: .viewer,
            defaults: isolatedDefaults(),
            seedSampleData: false
        )
        try store.refresh()

        XCTAssertThrowsError(try store.createBoard(name: "Not allowed")) { error in
            XCTAssertEqual(error as? TaskFlowError, .unauthorized)
        }
    }

    func testBlankBoardNameIsRejected() throws {
        let container = try makeContainer()
        let store = TaskFlowStore(
            context: ModelContext(container),
            userID: "test-user",
            defaults: isolatedDefaults(),
            seedSampleData: false
        )
        try store.refresh()

        XCTAssertThrowsError(try store.createBoard(name: "  ")) { error in
            XCTAssertEqual(error as? TaskFlowError, .invalidName)
        }
    }

    private func makeContainer() throws -> ModelContainer {
        try ModelContainer(
            for: BoardRecord.self,
            ColumnRecord.self,
            TaskCardRecord.self,
            ChecklistItemRecord.self,
            CommentRecord.self,
            ActivityRecord.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    private func isolatedDefaults() -> UserDefaults {
        let name = "TaskFlowTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }
}

@MainActor
final class AuthServiceTests: XCTestCase {
    func testAuthServiceUpdatesCurrentUserAfterSignIn() throws {
        let expectedUser = TaskFlowUser(
            id: "test-user",
            name: "Taylor",
            email: "taylor@example.com",
            role: .member
        )
        let repository = StubAuthenticationRepository(user: expectedUser)
        let auth = AuthService(repository: repository)

        try auth.signIn(email: expectedUser.email, password: "not-used-in-stub")

        XCTAssertEqual(auth.user, expectedUser)
    }

    private final class StubAuthenticationRepository: AuthenticationRepository {
        let user: TaskFlowUser

        init(user: TaskFlowUser) {
            self.user = user
        }

        func register(name: String, email: String, password: String, role: TaskFlowRole) throws -> TaskFlowUser {
            user
        }

        func signIn(email: String, password: String) throws -> TaskFlowUser {
            user
        }

        func restoreSession() throws -> TaskFlowUser? {
            user
        }

        func signOut() throws {}
    }
}
