import ComposableArchitecture
import FormattingKit
import Foundation

// MARK: - SelectionEngine

/// UUID-based state machine for enter/exit/toggle/selectAll/clear selection patterns.
/// All entity IDs are UUIDs, so this engine is intentionally UUID-specific
/// rather than generic over an arbitrary ID type.
///
/// ## Canonical Usage
///
/// 1. **Embed** as a child Scope in your feature reducer:
///
///     ```swift
///     @Reducer struct MyFeature {
///         @ObservableState struct State: Equatable {
///             var selection = SelectionEngine.State()
///             // ...
///         }
///         enum Action {
///             case selection(SelectionEngine.Action)
///             // ...
///         }
///         var body: some Reducer<State, Action> {
///             Scope(state: \.selection, action: \.selection) { SelectionEngine() }
///             Reduce { state, action in /* ... */ }
///         }
///     }
///     ```
///
/// 2. **Forward** semantic computed properties at the parent level for view ergonomics:
///
///     ```swift
///     extension MyFeature.State {
///         var isMultiSelectMode: Bool { selection.isEnabled }
///         var selectedIDs: Set<UUID> { selection.selected }
///         var selectedCount: Int { selection.selectedCount }
///     }
///     ```
///
/// 3. **Dispatch** actions via the scoped path: `store.send(.selection(.toggle(id)))`
///
/// ## Mode and Membership
///
/// ``State/isEnabled`` and ``State/selected`` are separate values. Only ``Action/enter`` and
/// ``Action/exit`` change the mode, and both also empty the selection. No other action reads or
/// changes the mode, so a feature that allows selection only in selection mode checks
/// ``State/isEnabled`` before it sends ``Action/toggle(_:)`` or ``Action/selectAll(_:)``.
///
/// The engine never sees the list itself. When items are deleted or filtered out, remove their IDs
/// in the parent reducer, in the same action that changes the list:
///
/// ```swift
/// state.selection.selected.formIntersection(state.items.map(\.id))
/// ```
///
/// For a selection held by a view without a reducer, or for IDs that are not `UUID`s, use
/// ``SelectionModeState``. Its entry and select-all behavior differ from this engine's.
@Reducer
public struct SelectionEngine {
    /// The observable state for the selection engine.
    @ObservableState
    public struct State: Equatable {
        /// Whether multi-selection mode is active.
        ///
        /// Independent of ``selected``: the mode can be active with nothing selected.
        public var isEnabled = false
        /// The set of currently selected entity IDs.
        ///
        /// May contain IDs of items that have since left the list, until the parent feature removes them.
        public var selected: Set<UUID> = []

        /// Whether at least one item is selected.
        public var hasSelection: Bool {
            !selected.isEmpty
        }

        /// The number of currently selected items.
        ///
        /// Counts every ID in ``selected``, including any whose item has left the list.
        public var selectedCount: Int {
            selected.count
        }

        /// Creates a new selection state.
        ///
        /// The two values are stored as given. Passing `selected` does not activate selection mode.
        ///
        /// - Parameters:
        ///   - isEnabled: Whether selection mode starts active. Defaults to `false`.
        ///   - selected: The initial set of selected IDs. Defaults to empty.
        public init(isEnabled: Bool = false, selected: Set<UUID> = []) {
            self.isEnabled = isEnabled
            self.selected = selected
        }
    }

    /// Actions that drive the selection state machine.
    @CasePathable
    public enum Action {
        /// Enter multi-selection mode, clearing any previous selection.
        ///
        /// To start with items selected, send ``toggle(_:)`` or ``selectAll(_:)`` after this action.
        case enter
        /// Exit multi-selection mode and clear the selection.
        case exit
        /// Toggle the selection state of a single entity.
        ///
        /// Removing the last selected ID does not exit selection mode. Send ``exit`` as well if the
        /// feature should leave selection mode when nothing is selected.
        case toggle(UUID)
        /// Replace the current selection with the given IDs.
        ///
        /// Repeated IDs count once, and an empty array empties the selection. IDs selected earlier
        /// but missing from the array are dropped, so pass every ID that should stay selected.
        /// Does not enter selection mode.
        case selectAll([UUID])
        /// Clear all selected items without exiting selection mode.
        case clear
    }

    /// Creates a new ``SelectionEngine`` reducer.
    public init() {}

    public var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .enter:
                state.isEnabled = true
                state.selected = []
                return .none

            case .exit:
                state.isEnabled = false
                state.selected = []
                return .none

            case let .toggle(id):
                state.selected.toggleMembership(id)
                return .none

            case let .selectAll(ids):
                state.selected = Set(ids)
                return .none

            case .clear:
                state.selected = []
                return .none
            }
        }
    }
}
