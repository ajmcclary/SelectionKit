import Foundation

// MARK: - Selection Mode State

/// Observable state for managing multi-select mode in list views.
///
/// Usage, with `Item` standing for any `Identifiable` model of your own:
/// ```swift
/// @State private var selectionState = SelectionModeState<Item.ID>()
///
/// List(items) { item in
///     Button {
///         selectionState.toggle(item.id)
///     } label: {
///         Label(item.name, systemImage: selectionState.isSelected(item.id) ? "checkmark.circle.fill" : "circle")
///     }
/// }
/// .toolbar {
///     Button(selectionState.isSelecting ? "Done" : "Select") {
///         selectionState.toggleSelectionMode()
///     }
/// }
/// .safeAreaInset(edge: .bottom) {
///     if selectionState.isSelecting && !selectionState.isEmpty {
///         Text("\(selectionState.count) selected")
///     }
/// }
/// ```
@MainActor
@Observable
public final class SelectionModeState<ID: Hashable & Sendable> {
    /// Whether selection mode is active.
    public var isSelecting = false

    /// The set of selected item IDs.
    public var selectedIds: Set<ID> = []

    /// Number of selected items.
    public var count: Int {
        selectedIds.count
    }

    /// Whether any items are selected.
    public var isEmpty: Bool {
        selectedIds.isEmpty
    }

    /// Creates a new selection mode state.
    public init() {}

    /// Check if a specific item is selected.
    public func isSelected(_ id: ID) -> Bool {
        selectedIds.contains(id)
    }

    /// Toggle selection for an item.
    public func toggle(_ id: ID) {
        if selectedIds.contains(id) {
            selectedIds.remove(id)
        } else {
            selectedIds.insert(id)
        }
    }

    /// Select all items from a collection.
    public func selectAll<C: Collection>(_ items: C) where C.Element: Identifiable, C.Element.ID == ID {
        for item in items {
            selectedIds.insert(item.id)
        }
    }

    /// Deselect all items.
    public func deselectAll() {
        selectedIds.removeAll()
    }

    /// Enter selection mode.
    public func enterSelectionMode() {
        isSelecting = true
    }

    /// Exit selection mode and clear selection.
    public func exitSelectionMode() {
        isSelecting = false
        selectedIds.removeAll()
    }

    /// Toggle selection mode.
    public func toggleSelectionMode() {
        if isSelecting {
            exitSelectionMode()
        } else {
            enterSelectionMode()
        }
    }
}
