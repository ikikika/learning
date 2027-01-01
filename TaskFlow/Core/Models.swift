import Foundation
import SwiftData

enum TaskFlowRole: String, CaseIterable, Codable, Hashable, Identifiable {
    case admin
    case member
    case viewer

    var id: String { rawValue }

    var title: String {
        rawValue.capitalized
    }

    var canEdit: Bool {
        self != .viewer
    }
}

struct TaskFlowUser: Codable, Equatable, Identifiable {
    let id: String
    var name: String
    var email: String
    var role: TaskFlowRole
}

@Model
final class BoardRecord {
    @Attribute(.unique) var id: String
    var ownerID: String
    var name: String
    var createdAt: Date
    var order: Int

    init(id: String = UUID().uuidString, ownerID: String, name: String, createdAt: Date = .now, order: Int = 0) {
        self.id = id
        self.ownerID = ownerID
        self.name = name
        self.createdAt = createdAt
        self.order = order
    }
}

@Model
final class ColumnRecord {
    @Attribute(.unique) var id: String
    var boardID: String
    var name: String
    var order: Int

    init(id: String = UUID().uuidString, boardID: String, name: String, order: Int) {
        self.id = id
        self.boardID = boardID
        self.name = name
        self.order = order
    }
}

@Model
final class TaskCardRecord {
    @Attribute(.unique) var id: String
    var boardID: String
    var columnID: String
    var title: String
    var details: String
    var assignee: String
    var dueDate: Date?
    var labels: [String]
    var order: Int
    var isCompleted: Bool
    var createdAt: Date
    var updatedAt: Date
    var completedAt: Date?

    init(
        id: String = UUID().uuidString,
        boardID: String,
        columnID: String,
        title: String,
        details: String = "",
        assignee: String = "",
        dueDate: Date? = nil,
        labels: [String] = [],
        order: Int = 0,
        isCompleted: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        completedAt: Date? = nil
    ) {
        self.id = id
        self.boardID = boardID
        self.columnID = columnID
        self.title = title
        self.details = details
        self.assignee = assignee
        self.dueDate = dueDate
        self.labels = labels
        self.order = order
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.completedAt = completedAt
    }
}

@Model
final class ChecklistItemRecord {
    @Attribute(.unique) var id: String
    var cardID: String
    var title: String
    var isComplete: Bool
    var order: Int

    init(id: String = UUID().uuidString, cardID: String, title: String, isComplete: Bool = false, order: Int = 0) {
        self.id = id
        self.cardID = cardID
        self.title = title
        self.isComplete = isComplete
        self.order = order
    }
}

@Model
final class CommentRecord {
    @Attribute(.unique) var id: String
    var cardID: String
    var author: String
    var body: String
    var createdAt: Date

    init(id: String = UUID().uuidString, cardID: String, author: String, body: String, createdAt: Date = .now) {
        self.id = id
        self.cardID = cardID
        self.author = author
        self.body = body
        self.createdAt = createdAt
    }
}

@Model
final class ActivityRecord {
    @Attribute(.unique) var id: String
    var ownerID: String
    var title: String
    var detail: String
    var createdAt: Date
    var isRead: Bool

    init(id: String = UUID().uuidString, ownerID: String, title: String, detail: String, createdAt: Date = .now, isRead: Bool = false) {
        self.id = id
        self.ownerID = ownerID
        self.title = title
        self.detail = detail
        self.createdAt = createdAt
        self.isRead = isRead
    }
}

struct StatusCount: Identifiable {
    let name: String
    let count: Int

    var id: String { name }
}

struct DailyCompletion: Identifiable {
    let date: Date
    let completed: Int
    let remaining: Int

    var id: Date { date }
}

enum TaskFlowError: LocalizedError, Equatable {
    case invalidName
    case lastColumn
    case missingBoard
    case missingColumn
    case missingCard
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .invalidName: "Please enter a name."
        case .lastColumn: "A board must have at least one list."
        case .missingBoard: "This board could not be found."
        case .missingColumn: "This list could not be found."
        case .missingCard: "This card could not be found."
        case .unauthorized: "This account does not have permission to make that change."
        }
    }
}
