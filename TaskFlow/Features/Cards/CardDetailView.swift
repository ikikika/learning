import SwiftUI

struct CardDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var store: TaskFlowStore
    let cardID: String
    let user: TaskFlowUser
    @State private var title = ""
    @State private var details = ""
    @State private var assignee = ""
    @State private var labelsText = ""
    @State private var selectedColumnID = ""
    @State private var hasDueDate = false
    @State private var dueDate = Date.now
    @State private var newChecklistTitle = ""
    @State private var newComment = ""
    @State private var isConfirmingDelete = false

    private var card: TaskCardRecord? { store.card(withID: cardID) }
    private var canEdit: Bool { user.role.canEdit }

    var body: some View {
        Group {
            if let card {
                Form {
                    Section("Card") {
                        TextField("Title", text: $title)
                            .accessibilityIdentifier("card.title")
                        TextField("Description", text: $details, axis: .vertical)
                            .lineLimit(3...8)
                        TextField("Assignee", text: $assignee)
                            .textContentType(.name)
                        Picker("List", selection: $selectedColumnID) {
                            ForEach(store.columns(for: card.boardID), id: \.id) { column in
                                Text(column.name).tag(column.id)
                            }
                        }
                        .disabled(!canEdit)
                        Toggle("Completed", isOn: Binding(
                            get: { card.isCompleted },
                            set: { setCompletion($0) }
                        ))
                        .disabled(!canEdit)
                    }

                    Section("Due date") {
                        Toggle("Set a due date", isOn: $hasDueDate)
                            .disabled(!canEdit)
                        if hasDueDate {
                            DatePicker("Due", selection: $dueDate)
                                .disabled(!canEdit)
                        }
                    }

                    Section("Labels") {
                        TextField("Comma-separated labels", text: $labelsText)
                            .disabled(!canEdit)
                    }

                    Section("Checklist") {
                        ForEach(store.items(for: cardID), id: \.id) { item in
                            Button {
                                do { try store.toggleChecklistItem(item.id) }
                                catch { store.errorMessage = error.localizedDescription }
                            } label: {
                                Label(
                                    item.title,
                                    systemImage: item.isComplete ? "checkmark.circle.fill" : "circle"
                                )
                                .foregroundStyle(item.isComplete ? .secondary : .primary)
                                .strikethrough(item.isComplete)
                            }
                            .disabled(!canEdit)
                            .swipeActions {
                                if canEdit {
                                    Button("Delete", systemImage: "trash", role: .destructive) {
                                        deleteChecklistItem(item.id)
                                    }
                                }
                            }
                        }
                        if canEdit {
                            HStack {
                                TextField("Add checklist item", text: $newChecklistTitle)
                                    .accessibilityIdentifier("card.checklist.input")
                                Button(action: addChecklistItem) {
                                    Image(systemName: "plus.circle.fill")
                                }
                                .disabled(newChecklistTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                                .accessibilityLabel("Add checklist item")
                            }
                        }
                    }

                    Section("Comments") {
                        if store.comments(for: cardID).isEmpty {
                            Text("No comments yet")
                                .foregroundStyle(.secondary)
                        }
                        ForEach(store.comments(for: cardID), id: \.id) { comment in
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text(comment.author).font(.subheadline.weight(.semibold))
                                    Spacer()
                                    Text(comment.createdAt, style: .relative)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Text(comment.body)
                                    .font(.subheadline)
                                    .textSelection(.enabled)
                            }
                            .padding(.vertical, 3)
                        }
                        if canEdit {
                            HStack(alignment: .bottom) {
                                TextField("Write a comment", text: $newComment, axis: .vertical)
                                    .lineLimit(1...4)
                                    .accessibilityIdentifier("card.comment.input")
                                Button(action: addComment) {
                                    Image(systemName: "arrow.up.circle.fill")
                                        .font(.title2)
                                }
                                .disabled(newComment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                                .accessibilityLabel("Post comment")
                            }
                        }
                    }
                }
                .navigationTitle("Card Details")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close") { dismiss() }
                    }
                    if canEdit {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save", action: save)
                                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                                .accessibilityIdentifier("card.save")
                        }
                        ToolbarItem(placement: .bottomBar) {
                            Button("Delete Card", role: .destructive) {
                                isConfirmingDelete = true
                            }
                        }
                    }
                }
                .confirmationDialog("Delete this card?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
                    Button("Delete Card", role: .destructive, action: deleteCard)
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("The card, checklist, and comments will be deleted.")
                }
                .onAppear { hydrate(from: card) }
                .taskFlowErrors(store)
            } else {
                ContentUnavailableView("Card unavailable", systemImage: "rectangle.slash")
            }
        }
    }

    private func hydrate(from card: TaskCardRecord) {
        title = card.title
        details = card.details
        assignee = card.assignee
        labelsText = card.labels.joined(separator: ", ")
        selectedColumnID = card.columnID
        hasDueDate = card.dueDate != nil
        dueDate = card.dueDate ?? .now
    }

    private func save() {
        do {
            try store.updateCard(
                cardID,
                title: title,
                details: details,
                assignee: assignee,
                dueDate: hasDueDate ? dueDate : nil,
                labels: labelsText.split(separator: ",").map(String.init)
            )
            if let card, selectedColumnID != card.columnID {
                try store.moveCard(cardID, toColumnID: selectedColumnID)
            }
            dismiss()
        } catch {
            store.errorMessage = error.localizedDescription
        }
    }

    private func setCompletion(_ completed: Bool) {
        do { try store.setCompletion(completed, for: cardID) }
        catch { store.errorMessage = error.localizedDescription }
    }

    private func addChecklistItem() {
        do {
            _ = try store.addChecklistItem(cardID: cardID, title: newChecklistTitle)
            newChecklistTitle = ""
        } catch {
            store.errorMessage = error.localizedDescription
        }
    }

    private func deleteChecklistItem(_ itemID: String) {
        do { try store.deleteChecklistItem(itemID) }
        catch { store.errorMessage = error.localizedDescription }
    }

    private func addComment() {
        do {
            _ = try store.addComment(cardID: cardID, author: user.name, body: newComment)
            newComment = ""
        } catch {
            store.errorMessage = error.localizedDescription
        }
    }

    private func deleteCard() {
        do {
            try store.deleteCard(cardID)
            dismiss()
        } catch {
            store.errorMessage = error.localizedDescription
        }
    }
}
