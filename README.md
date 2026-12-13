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

## Testing

```bash
swift test
```

## License

MIT. See [LICENSE](LICENSE).
