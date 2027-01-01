import SwiftUI

private struct TaskFlowErrorAlert: ViewModifier {
    @Bindable var store: TaskFlowStore

    func body(content: Content) -> some View {
        content.alert(
            "Something went wrong",
            isPresented: Binding(
                get: { store.errorMessage != nil },
                set: { if !$0 { store.errorMessage = nil } }
            )
        ) {
            Button("OK") { store.errorMessage = nil }
        } message: {
            Text(store.errorMessage ?? "Please try again.")
        }
    }
}

extension View {
    func taskFlowErrors(_ store: TaskFlowStore) -> some View {
        modifier(TaskFlowErrorAlert(store: store))
    }
}
