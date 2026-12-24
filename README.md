# SelectionKit

A multi-select engine for apps built with the
[Composable Architecture](https://github.com/pointfreeco/swift-composable-architecture).

- **`SelectionEngine`** is a reducer for the selection state of a list: enter and exit selection mode, toggle one
  item, select all, clear. IDs are `UUID`s. Embed it as a child with `Scope`.
- **`SelectionModeState`** is the same idea as an `@Observable` class, generic over the ID type, for a view that
  keeps its selection in `@State` and has no reducer.

SelectionKit depends on [FormattingKit](https://github.com/ajmcclary/FormattingKit) for `Set.toggleMembership(_:)`.

## Requirements

- Swift 6.3+ (Swift 6 language mode)
- macOS 15+, iOS 18+, visionOS 2+, tvOS 18+, watchOS 11+

## Installation

```swift
dependencies: [
    .package(url: "https://github.com/ajmcclary/SelectionKit.git", from: "1.0.0"),
],
targets: [
    .target(
        name: "MyFeature",
        dependencies: [
            .product(name: "SelectionKit", package: "SelectionKit"),
        ]
    ),
]
```

## Usage

```swift
import ComposableArchitecture
import SelectionKit

@Reducer
struct Library {
    @ObservableState
    struct State: Equatable {
        var selection = SelectionEngine.State()
    }

    enum Action {
        case selection(SelectionEngine.Action)
    }

    var body: some Reducer<State, Action> {
        Scope(state: \.selection, action: \.selection) { SelectionEngine() }
    }
}
```

A view sends `store.send(.selection(.toggle(id)))`, and a test drives the engine with a `TestStore`:

```swift
let store = TestStore(initialState: SelectionEngine.State(isEnabled: true)) { SelectionEngine() }

await store.send(.toggle(id)) {
    $0.selected = [id]
}
```

### Choosing and resetting

Use `SelectionEngine` when a reducer owns the selection and IDs are `UUID`s. Use `SelectionModeState` when a view owns
it, or for any other ID type. Both keep the mode and the selected IDs as separate values, but they differ on entry and
on select-all:

| Step | `SelectionEngine` | `SelectionModeState` | Mode afterwards |
| --- | --- | --- | --- |
| Enter | `.enter` empties the selection | `enterSelectionMode()` keeps it | On |
| Select all | `.selectAll(ids)` replaces the selection | `selectAll(items)` adds to it | Unchanged |
| Toggle the final item off | `.toggle(id)` leaves nothing selected | `toggle(id)` leaves nothing selected | Unchanged |
| Clear | `.clear` empties the selection | `deselectAll()` empties the selection | Unchanged |
| Exit | `.exit` empties the selection | `exitSelectionMode()` empties the selection | Off |

Toggling and selecting all work even when the mode is off, so check the mode first if your feature needs it on.

These tests run the same steps through each one:

```swift
import ComposableArchitecture
import Foundation
import SelectionKit
import Testing

@Test @MainActor
func engineSelection() async {
    let (first, second, third) = (UUID(), UUID(), UUID())
    let store = TestStore(initialState: SelectionEngine.State()) { SelectionEngine() }

    await store.send(.enter) { $0.isEnabled = true }
    await store.send(.toggle(first)) { $0.selected = [first] }
    // Replaces `first`; the repeated ID counts once.
    await store.send(.selectAll([second, third, second])) { $0.selected = [second, third] }
    await store.send(.clear) { $0.selected = [] } // Still in selection mode.
    await store.send(.exit) { $0.isEnabled = false }
}

struct Item: Identifiable {
    let id: String
}

@Test @MainActor
func modeStateSelection() {
    let selection = SelectionModeState<String>()

    selection.enterSelectionMode()
    selection.toggle("a")
    selection.selectAll([Item(id: "b"), Item(id: "c"), Item(id: "b")])
    #expect(selection.selectedIds == ["a", "b", "c"]) // Keeps "a"; the repeated ID counts once.

    selection.deselectAll()
    #expect(selection.isSelecting) // Still in selection mode.
    #expect(selection.isEmpty)

    selection.exitSelectionMode()
    #expect(!selection.isSelecting)
}
```

Neither type sees your list, so an ID stays selected, and counted, after its item is gone. When you delete or filter
items, remove the missing IDs at the same point:

```swift
// In the parent reducer, after changing state.items:
state.selection.selected.formIntersection(state.items.map(\.id))

// In the view that owns a SelectionModeState, after changing items:
selection.selectedIds.formIntersection(items.map(\.id))
```

This leaves the mode unchanged, even if nothing remains selected.

## Testing

```bash
swift test
```

## License

MIT. See [LICENSE](LICENSE).
