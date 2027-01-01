import SwiftUI
import UIKit

private struct CardSheet: Identifiable {
    let id: String
}

private enum ColumnTextPrompt: Equatable {
    case addCard
    case rename

    var title: String {
        switch self {
        case .addCard: "Add Card"
        case .rename: "Rename List"
        }
    }

    var fieldLabel: String {
        switch self {
        case .addCard: "Card title"
        case .rename: "List name"
        }
    }

    var actionTitle: String {
        switch self {
        case .addCard: "Add"
        case .rename: "Save"
        }
    }
}

struct BoardDetailView: View {
    @Bindable var store: TaskFlowStore
    let boardID: String
    let user: TaskFlowUser
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var activeCard: CardSheet?
    @State private var isAddingColumn = false
    @State private var newColumnName = ""
    @State private var searchText = ""
    @State private var search = DebouncedSearch()
    @State private var overdueOnly = false
    @State private var selectedLabel: String?

    private var board: BoardRecord? { store.board(withID: boardID) }
    private var columnWidth: CGFloat { horizontalSizeClass == .regular ? 340 : 290 }
    private var availableLabels: [String] {
        Array(Set(store.cards.filter { $0.boardID == boardID }.flatMap(\.labels))).sorted()
    }

    var body: some View {
        Group {
            if let board {
                ScrollView(.horizontal) {
                    LazyHStack(alignment: .top, spacing: 14) {
                        ForEach(store.columns(for: boardID), id: \.id) { column in
                            BoardColumnView(
                                store: store,
                                column: column,
                                boardID: boardID,
                                user: user,
                                width: columnWidth,
                                searchText: search.value,
                                overdueOnly: overdueOnly,
                                selectedLabel: selectedLabel,
                                openCard: { activeCard = CardSheet(id: $0) }
                            )
                        }
                        if user.role.canEdit {
                            Button {
                                newColumnName = ""
                                isAddingColumn = true
                            } label: {
                                Label("Add list", systemImage: "plus")
                                    .frame(width: columnWidth, height: 52)
                                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("board.addList")
                        }
                    }
                    .padding()
                }
                .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: store.cards.map(\.id))
                .background(Color(uiColor: .systemGroupedBackground))
                .navigationTitle(board.name)
                .navigationBarTitleDisplayMode(.inline)
                .searchable(text: $searchText, prompt: "Search cards")
                .onChange(of: searchText) { _, value in search.update(value) }
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Toggle("Overdue only", isOn: $overdueOnly)
                            if !availableLabels.isEmpty {
                                Divider()
                                Button("All labels") { selectedLabel = nil }
                                ForEach(availableLabels, id: \.self) { label in
                                    Button {
                                        selectedLabel = label
                                    } label: {
                                        if selectedLabel == label {
                                            Label(label, systemImage: "checkmark")
                                        } else {
                                            Text(label)
                                        }
                                    }
                                }
                            }
                        } label: {
                            Label("Filter", systemImage: selectedLabel == nil && !overdueOnly ? "line.3.horizontal.decrease" : "line.3.horizontal.decrease.circle.fill")
                        }
                        .accessibilityIdentifier("board.filters")
                    }
                }
                .refreshable {
                    do { try store.refresh() } catch { store.errorMessage = error.localizedDescription }
                }
            } else {
                ContentUnavailableView("Board unavailable", systemImage: "rectangle.slash")
            }
        }
        .sheet(item: $activeCard) { selection in
            NavigationStack {
                CardDetailView(store: store, cardID: selection.id, user: user)
            }
            .presentationDetents([.large])
        }
        .alert("New List", isPresented: $isAddingColumn) {
            TextField("List name", text: $newColumnName)
            Button("Cancel", role: .cancel) {}
            Button("Add", action: addColumn)
        } message: {
            Text("Add a list to this board.")
        }
        .taskFlowErrors(store)
    }

    private func addColumn() {
        do {
            _ = try store.createColumn(boardID: boardID, name: newColumnName)
            newColumnName = ""
        } catch {
            store.errorMessage = error.localizedDescription
        }
    }
}

private struct BoardColumnView: View {
    @Bindable var store: TaskFlowStore
    let column: ColumnRecord
    let boardID: String
    let user: TaskFlowUser
    let width: CGFloat
    let searchText: String
    let overdueOnly: Bool
    let selectedLabel: String?
    let openCard: (String) -> Void
    @State private var newCardTitle = ""
    @State private var textPrompt: ColumnTextPrompt?
    @State private var renamedTitle = ""
    @State private var isConfirmingDelete = false

    private var visibleCards: [TaskCardRecord] {
        store.cards(for: column.id).filter { card in
            let matchesSearch = searchText.isEmpty
                || card.title.localizedCaseInsensitiveContains(searchText)
                || card.details.localizedCaseInsensitiveContains(searchText)
            let matchesDue = !overdueOnly
                || (!card.isCompleted && (card.dueDate.map { Calendar.current.startOfDay(for: $0) < Calendar.current.startOfDay(for: .now) } ?? false))
            let matchesLabel = selectedLabel.map { card.labels.contains($0) } ?? true
            return matchesSearch && matchesDue && matchesLabel
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(column.name)
                    .font(.headline)
                    .lineLimit(1)
                Text("\(store.cards(for: column.id).count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(.quaternary, in: Capsule())
                Spacer(minLength: 0)
                if user.role.canEdit {
                    Menu {
                        Button("Add Card", systemImage: "plus") {
                            newCardTitle = ""
                            textPrompt = .addCard
                        }
                        Button("Rename List", systemImage: "pencil") {
                            renamedTitle = column.name
                            textPrompt = .rename
                        }
                        Button("Delete List", systemImage: "trash", role: .destructive) {
                            isConfirmingDelete = true
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .frame(minWidth: 32, minHeight: 32)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("List actions")
                }
            }

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 10) {
                    if visibleCards.isEmpty {
                        Text(store.cards(for: column.id).isEmpty ? "Drop cards here" : "No matching cards")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, minHeight: 72)
                            .background(.background.opacity(0.65), in: RoundedRectangle(cornerRadius: 12))
                    }

                    ForEach(visibleCards, id: \.id) { card in
                        Button {
                            openCard(card.id)
                        } label: {
                            TaskCardTile(card: card, itemCount: store.items(for: card.id).count)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("card.open.\(card.id)")
                        .draggable(card.id)
                        .dropDestination(for: String.self) { items, _ in
                            guard user.role.canEdit, let draggedID = items.first, store.card(withID: draggedID) != nil else {
                                return false
                            }
                            do {
                                try store.moveCard(draggedID, toColumnID: column.id, before: card.id)
                                return true
                            } catch {
                                store.errorMessage = error.localizedDescription
                                return false
                            }
                        }
                    }
                }
                .padding(.bottom, 4)
            }
            .scrollIndicators(.hidden)
            .frame(maxHeight: .infinity)

            if user.role.canEdit {
                Button {
                    newCardTitle = ""
                    textPrompt = .addCard
                } label: {
                    Label("Add a card", systemImage: "plus")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 5)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("column.addCard.\(column.id)")
            }
        }
        .padding(12)
        .frame(width: width)
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        .draggable("column:\(column.id)")
        .dropDestination(for: String.self) { items, _ in
            guard user.role.canEdit, let payload = items.first else { return false }
            do {
                if payload.hasPrefix("column:") {
                    try store.moveColumn(String(payload.dropFirst("column:".count)), before: column.id)
                    return true
                }
                guard store.card(withID: payload) != nil else { return false }
                try store.moveCard(payload, toColumnID: column.id)
                return true
            } catch {
                store.errorMessage = error.localizedDescription
                return false
            }
        }
        .alert(
            textPrompt?.title ?? "List",
            isPresented: Binding(
                get: { textPrompt != nil },
                set: { if !$0 { textPrompt = nil } }
            )
        ) {
            TextField(textPrompt?.fieldLabel ?? "List name", text: textPrompt == .addCard ? $newCardTitle : $renamedTitle)
            Button("Cancel", role: .cancel) { textPrompt = nil }
            Button(textPrompt?.actionTitle ?? "Save", action: saveTextPrompt)
        } message: {
            Text(textPrompt == .addCard ? "Create a card in \(column.name)." : "Update this list's name.")
        }
        .confirmationDialog(
            "Delete \(column.name)?",
            isPresented: $isConfirmingDelete,
            titleVisibility: .visible
        ) {
            Button("Delete List", role: .destructive, action: deleteColumn)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Its cards will be moved to another list on this board.")
        }
    }

    private func addCard() {
        do {
            _ = try store.createCard(boardID: boardID, columnID: column.id, title: newCardTitle)
            newCardTitle = ""
            textPrompt = nil
        } catch {
            store.errorMessage = error.localizedDescription
        }
    }

    private func renameColumn() {
        do {
            try store.renameColumn(column.id, name: renamedTitle)
            textPrompt = nil
        } catch {
            store.errorMessage = error.localizedDescription
        }
    }

    private func deleteColumn() {
        do {
            try store.deleteColumn(column.id)
        } catch {
            store.errorMessage = error.localizedDescription
        }

        private func saveTextPrompt() {
            switch textPrompt {
            case .addCard:
                addCard()
            case .rename:
                renameColumn()
            case nil:
                break
            }
        }
    }
}

private struct TaskCardTile: View {
    let card: TaskCardRecord
    let itemCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            if !card.labels.isEmpty {
                HStack(spacing: 5) {
                    ForEach(card.labels.prefix(3), id: \.self) { label in
                        Text(label)
                            .font(.caption2.weight(.medium))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 4)
                            .background(.tint.opacity(0.13), in: Capsule())
                    }
                }
            }
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: card.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(card.isCompleted ? .green : .secondary)
                    .accessibilityHidden(true)
                Text(card.title)
                    .font(.subheadline.weight(.medium))
                    .strikethrough(card.isCompleted)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if !card.details.isEmpty {
                Text(card.details)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            HStack {
                if let dueDate = card.dueDate {
                    Label(dueDate.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                        .foregroundStyle(dueDate < .now && !card.isCompleted ? .red : .secondary)
                }
                if !card.assignee.isEmpty {
                    Label(card.assignee, systemImage: "person")
                        .lineLimit(1)
                }
                if itemCount > 0 {
                    Label("\(itemCount)", systemImage: "checklist")
                }
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(.quaternary, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens card details")
    }
}
