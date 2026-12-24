import ComposableArchitecture
import Foundation
import SelectionKit
import Testing

@Suite("SelectionEngine")
struct SelectionEngineTests {
    @Test("enter enables mode and clears selection")
    func enter_enablesModeAndClearsSelection() async {
        let store = await TestStore(
            initialState: SelectionEngine.State(selected: [UUID()])
        ) { SelectionEngine() }

        await store.send(.enter) {
            $0.isEnabled = true
            $0.selected = []
        }
    }

    @Test("exit disables mode and clears selection")
    func exit_disablesModeAndClearsSelection() async {
        let id = UUID()
        let store = await TestStore(
            initialState: SelectionEngine.State(isEnabled: true, selected: [id])
        ) { SelectionEngine() }

        await store.send(.exit) {
            $0.isEnabled = false
            $0.selected = []
        }
    }

    @Test("toggle adds UUID when absent")
    func toggle_addsWhenAbsent() async {
        let id = UUID()
        let store = await TestStore(
            initialState: SelectionEngine.State(isEnabled: true)
        ) { SelectionEngine() }

        await store.send(.toggle(id)) {
            $0.selected = [id]
        }
    }

    @Test("toggle removes UUID when present")
    func toggle_removesWhenPresent() async {
        let id = UUID()
        let store = await TestStore(
            initialState: SelectionEngine.State(isEnabled: true, selected: [id])
        ) { SelectionEngine() }

        await store.send(.toggle(id)) {
            $0.selected = []
        }
    }

    @Test("selectAll replaces entire set")
    func selectAll_replacesEntireSet() async {
        let existing = UUID()
        let ids = [UUID(), UUID(), UUID()]
        let store = await TestStore(
            initialState: SelectionEngine.State(isEnabled: true, selected: [existing])
        ) { SelectionEngine() }

        await store.send(.selectAll(ids)) {
            $0.selected = Set(ids)
        }
    }

    @Test("clear empties selection without exiting mode")
    func clear_emptiesSelectionWithoutExitingMode() async {
        let id = UUID()
        let store = await TestStore(
            initialState: SelectionEngine.State(isEnabled: true, selected: [id])
        ) { SelectionEngine() }

        await store.send(.clear) {
            $0.selected = []
        }
    }

    @Test("selectAll with duplicate IDs, then clear, then exit")
    @MainActor
    func selectAllWithDuplicates_thenClear_thenExit() async {
        let first = UUID()
        let second = UUID()
        let third = UUID()
        let store = TestStore(initialState: SelectionEngine.State()) { SelectionEngine() }

        await store.send(.enter) {
            $0.isEnabled = true
        }
        await store.send(.toggle(first)) {
            $0.selected = [first]
        }

        await store.send(.selectAll([second, third, second])) {
            $0.selected = [second, third]
        }
        #expect(store.state.isEnabled)
        #expect(store.state.selectedCount == 2)

        await store.send(.clear) {
            $0.selected = []
        }
        #expect(store.state.isEnabled)

        await store.send(.exit) {
            $0.isEnabled = false
        }
        #expect(store.state.selected.isEmpty)
    }

    @Test("removing IDs of deleted items leaves the mode unchanged")
    func removingDeletedIDs_leavesModeUnchanged() {
        let kept = UUID()
        let deleted = UUID()
        var state = SelectionEngine.State(isEnabled: true, selected: [kept, deleted])

        state.selected.formIntersection([kept])

        #expect(state.selected == [kept])
        #expect(state.isEnabled)
    }

    @Test("hasSelection is true when items selected")
    func hasSelection_trueWhenItemsSelected() {
        let state = SelectionEngine.State(selected: [UUID()])
        #expect(state.hasSelection == true)
    }

    @Test("hasSelection is false when empty")
    func hasSelection_falseWhenEmpty() {
        let state = SelectionEngine.State()
        #expect(state.hasSelection == false)
    }

    @Test("selectedCount matches set count")
    func selectedCount_matchesSetCount() {
        let state = SelectionEngine.State(selected: [UUID(), UUID()])
        #expect(state.selectedCount == 2)
    }

    @Test("default state is disabled with empty selection")
    func defaultState_isDisabledWithEmptySelection() {
        let state = SelectionEngine.State()
        #expect(state.isEnabled == false)
        #expect(state.selected.isEmpty)
        #expect(state.hasSelection == false)
        #expect(state.selectedCount == 0)
    }
}
