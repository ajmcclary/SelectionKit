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
///         if selectionState.isSelecting {
///             selectionState.toggle(item.id)
///         }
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
///
/// ## Mode and Membership
///
/// ``isSelecting`` and ``selectedIds`` are separate values. Entering selection mode keeps the IDs
/// already selected; exiting removes them. ``toggle(_:)``, ``selectAll(_:)`` and ``deselectAll()``
/// neither read nor change the mode, so check ``isSelecting`` first, as above, if items should be
/// selectable only in selection mode.
///
/// This object never sees the list itself. When items are deleted or filtered out, remove their IDs
/// where the list changes:
///
/// ```swift
/// selectionState.selectedIds.formIntersection(items.map(\.id))
/// ```
///
/// All access is on the main actor. For selection that belongs to a reducer, use ``SelectionEngine``,
/// which clears on entry and replaces the selection on select-all.
@MainActor
@Observable
public final class SelectionModeState<ID: Hashable & Sendable> {
    /// Whether selection mode is active.
    ///
    /// Setting this directly leaves ``selectedIds`` unchanged. Use ``exitSelectionMode()`` to leave
    /// the mode and clear the selection together.
    public var isSelecting = false

    /// The set of selected item IDs.
    ///
    /// May contain IDs of items that have since left the list, until the owner removes them.
    public var selectedIds: Set<ID> = []

    /// Number of selected items.
    ///
    /// Counts every ID in ``selectedIds``, including any whose item has left the list.
    public var count: Int {
        selectedIds.count
    }

    /// Whether any items are selected.
    public var isEmpty: Bool {
        selectedIds.isEmpty
    }

    /// Creates a new selection mode state, with the mode inactive and nothing selected.
    public init() {}

    /// Check if a specific item is selected.
    public func isSelected(_ id: ID) -> Bool {
        selectedIds.contains(id)
    }

    /// Toggle selection for an item.
    ///
    /// Removing the last selected ID does not exit selection mode. Call ``exitSelectionMode()`` as well if
    /// the view should leave selection mode when nothing is selected.
    public func toggle(_ id: ID) {
        if selectedIds.contains(id) {
            selectedIds.remove(id)
        } else {
            selectedIds.insert(id)
        }
    }

    /// Select all items from a collection, keeping any IDs already selected.
    ///
    /// Repeated IDs count once, and an empty collection adds nothing. To select only these items,
    /// call ``deselectAll()`` first. Does not enter selection mode.
    public func selectAll<C: Collection>(_ items: C) where C.Element: Identifiable, C.Element.ID == ID {
        for item in items {
            selectedIds.insert(item.id)
        }
    }

    /// Deselect all items without exiting selection mode.
    public func deselectAll() {
        selectedIds.removeAll()
    }

    /// Enter selection mode, keeping any IDs already selected.
    ///
    /// Call ``deselectAll()`` first if the view must start with nothing selected.
    public func enterSelectionMode() {
        isSelecting = true
    }

    /// Exit selection mode and clear selection.
    public func exitSelectionMode() {
        isSelecting = false
        selectedIds.removeAll()
    }

    /// Toggle selection mode.
    ///
    /// Leaving the mode this way clears the selection, as ``exitSelectionMode()`` does.
    public func toggleSelectionMode() {
        if isSelecting {
            exitSelectionMode()
        } else {
            enterSelectionMode()
        }
    }
}
