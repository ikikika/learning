import SwiftUI

struct InboxView: View {
    @Bindable var store: TaskFlowStore

    var body: some View {
        Group {
            if store.activities.isEmpty {
                ContentUnavailableView("No activity", systemImage: "bell", description: Text("Board updates will appear here."))
            } else {
                List {
                    ForEach(store.activities, id: \.id) { activity in
                        Button {
                            do { try store.markActivityRead(activity.id) }
                            catch { store.errorMessage = error.localizedDescription }
                        } label: {
                            HStack(alignment: .top, spacing: 12) {
                                Circle()
                                    .fill(activity.isRead ? Color.clear : Color.accentColor)
                                    .frame(width: 8, height: 8)
                                    .padding(.top, 6)
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(activity.title).font(.subheadline.weight(.semibold))
                                        Spacer()
                                        Text(activity.createdAt, style: .relative)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    if !activity.detail.isEmpty {
                                        Text(activity.detail)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(2)
                                    }
                                }
                                .foregroundStyle(.primary)
                            }
                            .padding(.vertical, 4)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(activity.title). \(activity.detail). \(activity.isRead ? "Read" : "Unread")")
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Activity")
        .toolbar {
            if store.unreadActivityCount > 0 {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Mark All Read") {
                        do { try store.markAllActivitiesRead() }
                        catch { store.errorMessage = error.localizedDescription }
                    }
                }
            }
        }
        .taskFlowErrors(store)
    }
}
