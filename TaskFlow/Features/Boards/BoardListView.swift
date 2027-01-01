import SwiftUI

private enum BoardNamePrompt: Equatable {
    case create
    case rename

    var title: String {
        switch self {
        case .create: "New Board"
        case .rename: "Rename Board"
        }
    }

    var fieldLabel: String { "Board name" }

    var actionTitle: String {
        switch self {
        case .create: "Create"
        case .rename: "Save"
        }
    }
}

struct BoardListView: View {
    @Bindable var store: TaskFlowStore
    let user: TaskFlowUser
    @State private var searchText = ""
    @State private var search = DebouncedSearch()
    @State private var newBoardName = ""
    @State private var boardBeingRenamed: BoardRecord?
    @State private var renameText = ""
    @State private var boardBeingDeleted: BoardRecord?
    @State private var namePrompt: BoardNamePrompt?

    private var visibleBoards: [BoardRecord] {
        let query = search.value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return store.boards }
        return store.boards.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        List {
            if visibleBoards.isEmpty {
                ContentUnavailableView(
                    searchText.isEmpty ? "No boards yet" : "No matching boards",
                    systemImage: "square.3.layers.3d",
                    description: Text(searchText.isEmpty ? "Create a board to organize your work." : "Try a different search.")
                )
                .listRowSeparator(.hidden)
            } else {
                ForEach(visibleBoards, id: \.id) { board in
                    NavigationLink(value: board.id) {
                        BoardRow(board: board, store: store)
                    }
                    .accessibilityIdentifier("board.row.\(board.id)")
                    .contextMenu {
                        if user.role.canEdit {
                            Button("Rename", systemImage: "pencil") {
                                renameText = board.name
                                boardBeingRenamed = board
                                namePrompt = .rename
                            }
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                boardBeingDeleted = board
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Boards")
        .searchable(text: $searchText, prompt: "Search boards")
        .onChange(of: searchText) { _, value in search.update(value) }
        .toolbar {
            if user.role.canEdit {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        newBoardName = ""
                        namePrompt = .create
                    } label: {
                        Label("New Board", systemImage: "plus")
                    }
                    .accessibilityIdentifier("boards.create")
                }
            }
        }
        .refreshable {
            do { try store.refresh() } catch { store.errorMessage = error.localizedDescription }
        }
        .alert(
            namePrompt?.title ?? "Board",
            isPresented: Binding(
                get: { namePrompt != nil },
                set: { if !$0 { namePrompt = nil; boardBeingRenamed = nil } }
            )
        ) {
            TextField(namePrompt?.fieldLabel ?? "Board name", text: namePrompt == .rename ? $renameText : $newBoardName)
            Button("Cancel", role: .cancel) {
                namePrompt = nil
                boardBeingRenamed = nil
            }
            Button(namePrompt?.actionTitle ?? "Save", action: saveNamePrompt)
        } message: {
            Text(namePrompt == .create ? "Choose a name for your board." : "Update this board's name.")
        }
        .confirmationDialog(
            "Delete \(boardBeingDeleted?.name ?? "board")?",
            isPresented: Binding(
                get: { boardBeingDeleted != nil },
                set: { if !$0 { boardBeingDeleted = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete Board", role: .destructive, action: deleteBoard)
            Button("Cancel", role: .cancel) { boardBeingDeleted = nil }
        } message: {
            Text("All lists and cards on this board will be deleted.")
        }
        .taskFlowErrors(store)
    }

    private func createBoard() {
        do {
            _ = try store.createBoard(name: newBoardName)
            newBoardName = ""
            namePrompt = nil
        } catch {
            store.errorMessage = error.localizedDescription
        }
    }

    private func renameBoard() {
        guard let board = boardBeingRenamed else { return }
        do {
            try store.renameBoard(board.id, name: renameText)
            boardBeingRenamed = nil
            namePrompt = nil
        } catch {
            store.errorMessage = error.localizedDescription
        }
    }

    private func saveNamePrompt() {
        switch namePrompt {
        case .create:
            createBoard()
        case .rename:
            renameBoard()
        case nil:
            break
        }
    }

    private func deleteBoard() {
        guard let board = boardBeingDeleted else { return }
        do {
            try store.deleteBoard(board.id)
            boardBeingDeleted = nil
        } catch {
            store.errorMessage = error.localizedDescription
        }
    }
}

private struct BoardRow: View {
    let board: BoardRecord
    @Bindable var store: TaskFlowStore

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "rectangle.3.group")
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: 42, height: 42)
                .background(.tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 4) {
                Text(board.name)
                    .font(.headline)
                Text("\(store.columns(for: board.id).count) lists · \(store.cards.filter { $0.boardID == board.id }.count) cards")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
