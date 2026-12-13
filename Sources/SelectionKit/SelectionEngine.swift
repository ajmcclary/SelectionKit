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
@Reducer
public struct SelectionEngine {
    /// The observable state for the selection engine.
    @ObservableState
    public struct State: Equatable {
        /// Whether multi-selection mode is active.
        public var isEnabled = false
        /// The set of currently selected entity IDs.
        public var selected: Set<UUID> = []

        /// Whether at least one item is selected.
        public var hasSelection: Bool {
            !selected.isEmpty
        }

        /// The number of currently selected items.
        public var selectedCount: Int {
            selected.count
        }

        /// Creates a new selection state.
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
        case enter
        /// Exit multi-selection mode and clear the selection.
        case exit
        /// Toggle the selection state of a single entity.
        case toggle(UUID)
        /// Replace the current selection with the given IDs.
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
