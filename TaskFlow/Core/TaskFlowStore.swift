import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class TaskFlowStore {
    @ObservationIgnored private let context: ModelContext
    @ObservationIgnored private let userID: String
    @ObservationIgnored private let role: TaskFlowRole
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let seedSampleData: Bool

    private(set) var boards: [BoardRecord] = []
    private(set) var columns: [ColumnRecord] = []
    private(set) var cards: [TaskCardRecord] = []
    private(set) var checklistItems: [ChecklistItemRecord] = []
    private(set) var comments: [CommentRecord] = []
    private(set) var activities: [ActivityRecord] = []
    var errorMessage: String?

    init(
        context: ModelContext,
        userID: String,
        role: TaskFlowRole = .member,
        defaults: UserDefaults = .standard,
        seedSampleData: Bool = true
    ) {
        self.context = context
        self.userID = userID
        self.role = role
        self.defaults = defaults
        self.seedSampleData = seedSampleData
    }

    var unreadActivityCount: Int {
        activities.filter { !$0.isRead }.count
    }

    func columns(for boardID: String) -> [ColumnRecord] {
        columns.filter { $0.boardID == boardID }.sorted { $0.order < $1.order }
    }

    func cards(for columnID: String) -> [TaskCardRecord] {
        cards.filter { $0.columnID == columnID }.sorted { $0.order < $1.order }
    }

    func items(for cardID: String) -> [ChecklistItemRecord] {
        checklistItems.filter { $0.cardID == cardID }.sorted { $0.order < $1.order }
    }

    func comments(for cardID: String) -> [CommentRecord] {
        comments.filter { $0.cardID == cardID }.sorted { $0.createdAt < $1.createdAt }
    }

    func board(withID id: String) -> BoardRecord? {
        boards.first { $0.id == id }
    }

    func card(withID id: String) -> TaskCardRecord? {
        cards.first { $0.id == id }
    }

    func refresh() throws {
        try fetchData()
        let seedKey = "taskflow.sampleDataCreated.\(userID)"
        if !boards.isEmpty {
            defaults.set(true, forKey: seedKey)
        }
        if seedSampleData && boards.isEmpty && !defaults.bool(forKey: seedKey) {
            try seedSampleBoard()
            defaults.set(true, forKey: seedKey)
            try fetchData()
        }
    }

    @discardableResult
    func createBoard(name: String) throws -> BoardRecord {
        try requireEditPermission()
        let cleanName = try validated(name)
        let board = BoardRecord(ownerID: userID, name: cleanName, order: (boards.map(\.order).max() ?? -1) + 1)
        context.insert(board)
        for (order, name) in ["To do", "In progress", "Done"].enumerated() {
            context.insert(ColumnRecord(boardID: board.id, name: name, order: order))
        }
        try save(activityTitle: "Board created", detail: cleanName)
        return board
    }

    func renameBoard(_ boardID: String, name: String) throws {
        try requireEditPermission()
        guard let board = board(withID: boardID) else { throw TaskFlowError.missingBoard }
        board.name = try validated(name)
        try save(activityTitle: "Board renamed", detail: board.name)
    }

    func deleteBoard(_ boardID: String) throws {
        try requireEditPermission()
        guard let board = board(withID: boardID) else { throw TaskFlowError.missingBoard }
        let boardColumns = columns(for: boardID)
        let boardCards = cards.filter { $0.boardID == boardID }
        let cardIDs = Set(boardCards.map(\.id))
        for card in boardCards {
            cancelReminder(for: card.id)
        }
        for item in checklistItems where cardIDs.contains(item.cardID) {
            context.delete(item)
        }
        for comment in comments where cardIDs.contains(comment.cardID) {
            context.delete(comment)
        }
        for card in boardCards {
            context.delete(card)
        }
        for column in boardColumns {
            context.delete(column)
        }
        for (order, remainingBoard) in boards.filter({ $0.id != boardID }).enumerated() {
            remainingBoard.order = order
        }
        context.delete(board)
        try save(activityTitle: "Board deleted", detail: board.name)
    }

    @discardableResult
    func createColumn(boardID: String, name: String) throws -> ColumnRecord {
        try requireEditPermission()
        guard board(withID: boardID) != nil else { throw TaskFlowError.missingBoard }
        let column = ColumnRecord(
            boardID: boardID,
            name: try validated(name),
            order: (columns(for: boardID).map(\.order).max() ?? -1) + 1
        )
        context.insert(column)
        try save(activityTitle: "List created", detail: column.name)
        return column
    }

    func renameColumn(_ columnID: String, name: String) throws {
        try requireEditPermission()
        guard let column = columns.first(where: { $0.id == columnID }) else {
            throw TaskFlowError.missingColumn
        }
        column.name = try validated(name)
        try save(activityTitle: "List renamed", detail: column.name)
    }

    func deleteColumn(_ columnID: String) throws {
        try requireEditPermission()
        guard let column = columns.first(where: { $0.id == columnID }) else {
            throw TaskFlowError.missingColumn
        }
        let boardColumns = columns(for: column.boardID)
        guard boardColumns.count > 1,
              let destination = boardColumns.first(where: { $0.id != columnID })
        else { throw TaskFlowError.lastColumn }
        let movedCards = cards(for: columnID)
        let firstDestinationOrder = (cards(for: destination.id).map(\.order).max() ?? -1) + 1
        for (order, card) in movedCards.enumerated() {
            card.columnID = destination.id
            card.order = firstDestinationOrder + order
        }
        context.delete(column)
        try save(activityTitle: "List deleted", detail: column.name)
    }

    func moveColumn(_ columnID: String, before targetID: String) throws {
        try requireEditPermission()
        guard let source = columns.first(where: { $0.id == columnID }),
              source.id != targetID,
              let target = columns.first(where: { $0.id == targetID }),
              source.boardID == target.boardID
        else { return }

        var ordered = columns(for: source.boardID)
        ordered.removeAll { $0.id == columnID }
        let targetIndex = ordered.firstIndex { $0.id == targetID } ?? ordered.endIndex
        ordered.insert(source, at: targetIndex)
        for (index, column) in ordered.enumerated() {
            column.order = index
        }
        try save(activityTitle: "Lists reordered", detail: source.name)
    }

    @discardableResult
    func createCard(boardID: String, columnID: String, title: String) throws -> TaskCardRecord {
        try requireEditPermission()
        guard board(withID: boardID) != nil else { throw TaskFlowError.missingBoard }
        guard columns.contains(where: { $0.id == columnID && $0.boardID == boardID }) else {
            throw TaskFlowError.missingColumn
        }
        let card = TaskCardRecord(
            boardID: boardID,
            columnID: columnID,
            title: try validated(title),
            order: (cards(for: columnID).map(\.order).max() ?? -1) + 1
        )
        context.insert(card)
        try save(activityTitle: "Card created", detail: card.title)
        scheduleReminder(for: card)
        return card
    }

    func updateCard(
        _ cardID: String,
        title: String,
        details: String,
        assignee: String,
        dueDate: Date?,
        labels: [String]
    ) throws {
        try requireEditPermission()
        guard let card = card(withID: cardID) else { throw TaskFlowError.missingCard }
        card.title = try validated(title)
        card.details = details.trimmingCharacters(in: .whitespacesAndNewlines)
        card.assignee = assignee.trimmingCharacters(in: .whitespacesAndNewlines)
        card.dueDate = dueDate
        card.labels = Array(Set(labels.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty })).sorted()
        card.updatedAt = .now
        try save(activityTitle: "Card updated", detail: card.title)
        scheduleReminder(for: card)
    }

    func moveCard(_ cardID: String, toColumnID columnID: String, before targetID: String? = nil) throws {
        try requireEditPermission()
        guard let card = card(withID: cardID) else { throw TaskFlowError.missingCard }
        guard let destination = columns.first(where: { $0.id == columnID }),
              destination.boardID == card.boardID
        else {
            throw TaskFlowError.missingColumn
        }

        var destinationCards = cards(for: columnID).filter { $0.id != cardID }
        let insertionIndex: Int
        if let targetID, let index = destinationCards.firstIndex(where: { $0.id == targetID }) {
            insertionIndex = index
        } else {
            insertionIndex = destinationCards.endIndex
        }
        destinationCards.insert(card, at: insertionIndex)
        card.columnID = columnID
        card.updatedAt = .now
        for (index, item) in destinationCards.enumerated() {
            item.order = index
        }
        try save(activityTitle: "Card moved", detail: "\(card.title) · \(destination.name)")
    }

    func setCompletion(_ isCompleted: Bool, for cardID: String) throws {
        try requireEditPermission()
        guard let card = card(withID: cardID) else { throw TaskFlowError.missingCard }
        card.isCompleted = isCompleted
        card.completedAt = isCompleted ? .now : nil
        card.updatedAt = .now
        try save(activityTitle: isCompleted ? "Card completed" : "Card reopened", detail: card.title)
        scheduleReminder(for: card)
    }

    @discardableResult
    func addChecklistItem(cardID: String, title: String) throws -> ChecklistItemRecord {
        try requireEditPermission()
        guard card(withID: cardID) != nil else { throw TaskFlowError.missingCard }
        let item = ChecklistItemRecord(
            cardID: cardID,
            title: try validated(title),
            order: (items(for: cardID).map(\.order).max() ?? -1) + 1
        )
        context.insert(item)
        try save(activityTitle: "Checklist updated", detail: item.title)
        return item
    }

    func toggleChecklistItem(_ itemID: String) throws {
        try requireEditPermission()
        guard let item = checklistItems.first(where: { $0.id == itemID }) else { return }
        item.isComplete.toggle()
        try save()
    }

    func deleteChecklistItem(_ itemID: String) throws {
        try requireEditPermission()
        guard let item = checklistItems.first(where: { $0.id == itemID }) else { return }
        context.delete(item)
        try save()
    }

    @discardableResult
    func addComment(cardID: String, author: String, body: String) throws -> CommentRecord {
        try requireEditPermission()
        guard card(withID: cardID) != nil else { throw TaskFlowError.missingCard }
        let cleanBody = try validated(body)
        let comment = CommentRecord(cardID: cardID, author: author, body: cleanBody)
        context.insert(comment)
        try save(activityTitle: "Comment added", detail: cleanBody)
        return comment
    }

    func deleteCard(_ cardID: String) throws {
        try requireEditPermission()
        guard let card = card(withID: cardID) else { throw TaskFlowError.missingCard }
        for item in items(for: cardID) { context.delete(item) }
        for comment in comments(for: cardID) { context.delete(comment) }
        context.delete(card)
        try save(activityTitle: "Card deleted", detail: card.title)
        cancelReminder(for: cardID)
    }

    func markActivityRead(_ activityID: String) throws {
        guard let activity = activities.first(where: { $0.id == activityID }) else { return }
        activity.isRead = true
        try save()
    }

    func markAllActivitiesRead() throws {
        for activity in activities where !activity.isRead {
            activity.isRead = true
        }
        try save()
    }

    func statusCounts(for boardID: String? = nil) -> [StatusCount] {
        let selectedBoards = boardID.map { [$0] } ?? boards.map(\.id)
            let selectedColumns = columns.filter { selectedBoards.contains($0.boardID) }
            let columnsByName = Dictionary(grouping: selectedColumns, by: \.name)
            return columnsByName.map { entry in
                let columnIDs = Set(entry.value.map(\.id))
                return StatusCount(
                    name: entry.key,
                    count: cards.filter { columnIDs.contains($0.columnID) }.count
                )
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    func overdueCount(on date: Date = .now) -> Int {
        cards.filter { !$0.isCompleted && ($0.dueDate.map { Calendar.current.startOfDay(for: $0) < Calendar.current.startOfDay(for: date) } ?? false) }.count
    }

    func completions(inLast days: Int) -> [DailyCompletion] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let start = calendar.date(byAdding: .day, value: -(max(days, 1) - 1), to: today) ?? today
        return (0..<max(days, 1)).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: start),
                  let nextDay = calendar.date(byAdding: .day, value: 1, to: date)
            else { return nil }
            let completed = cards.filter {
                guard let completedAt = $0.completedAt else { return false }
                return completedAt >= date && completedAt < nextDay
            }.count
            let remaining = cards.filter { card in
                guard card.createdAt < nextDay else { return false }
                return card.completedAt.map { $0 >= nextDay } ?? true
            }.count
            return DailyCompletion(date: date, completed: completed, remaining: remaining)
        }
    }

    private func fetchData() throws {
        boards = try context.fetch(FetchDescriptor<BoardRecord>())
            .filter { $0.ownerID == userID }
            .sorted { $0.order < $1.order }
        let boardIDs = Set(boards.map(\.id))
        columns = try context.fetch(FetchDescriptor<ColumnRecord>())
            .filter { boardIDs.contains($0.boardID) }
            .sorted { $0.order < $1.order }
        let columnIDs = Set(columns.map(\.id))
        cards = try context.fetch(FetchDescriptor<TaskCardRecord>())
            .filter { boardIDs.contains($0.boardID) && columnIDs.contains($0.columnID) }
            .sorted { $0.order < $1.order }
        let cardIDs = Set(cards.map(\.id))
        checklistItems = try context.fetch(FetchDescriptor<ChecklistItemRecord>())
            .filter { cardIDs.contains($0.cardID) }
            .sorted { $0.order < $1.order }
        comments = try context.fetch(FetchDescriptor<CommentRecord>())
            .filter { cardIDs.contains($0.cardID) }
            .sorted { $0.createdAt < $1.createdAt }
        activities = try context.fetch(FetchDescriptor<ActivityRecord>())
            .filter { $0.ownerID == userID }
            .sorted { $0.createdAt > $1.createdAt }
    }

    private func seedSampleBoard() throws {
        let board = BoardRecord(ownerID: userID, name: "Getting Started", order: 0)
        context.insert(board)
        let todo = ColumnRecord(boardID: board.id, name: "To do", order: 0)
        let doing = ColumnRecord(boardID: board.id, name: "In progress", order: 1)
        let done = ColumnRecord(boardID: board.id, name: "Done", order: 2)
        context.insert(todo)
        context.insert(doing)
        context.insert(done)
        context.insert(TaskCardRecord(
            boardID: board.id,
            columnID: todo.id,
            title: "Explore your board",
            details: "Open this card to edit its details, labels, and due date.",
            labels: ["Welcome"],
            order: 0
        ))
        context.insert(TaskCardRecord(
            boardID: board.id,
            columnID: doing.id,
            title: "Move a card",
            details: "Drag cards between lists, or use the list picker in card details.",
            order: 0
        ))
        context.insert(TaskCardRecord(
            boardID: board.id,
            columnID: done.id,
            title: "Create your first TaskFlow account",
            order: 0,
            isCompleted: true,
            completedAt: .now
        ))
        context.insert(ActivityRecord(ownerID: userID, title: "Welcome to TaskFlow", detail: "Your private sample board is ready."))
        try context.save()
    }

    private func save(activityTitle: String? = nil, detail: String = "") throws {
        if let activityTitle {
            context.insert(ActivityRecord(ownerID: userID, title: activityTitle, detail: detail))
        }
        do {
            try context.save()
            try fetchData()
        } catch {
            context.rollback()
            throw error
        }
    }

    private func validated(_ value: String) throws -> String {
        let result = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !result.isEmpty else { throw TaskFlowError.invalidName }
        return result
    }

    private func requireEditPermission() throws {
        guard role.canEdit else { throw TaskFlowError.unauthorized }
    }

    private func scheduleReminder(for card: TaskCardRecord) {
        guard defaults.bool(forKey: "taskflow.remindersEnabled") else { return }
        Task {
            do {
                try await ReminderScheduler.shared.schedule(for: card)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func cancelReminder(for cardID: String) {
        Task {
            await ReminderScheduler.shared.cancel(cardID: cardID)
        }
    }
}
