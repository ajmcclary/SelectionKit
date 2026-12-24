import Foundation
import SelectionKit
import Testing

// MARK: - SelectionModeStateTests

@Suite("SelectionModeState")
@MainActor
struct SelectionModeStateTests {
    @Test("toggle adds item when absent")
    func toggle_addsWhenAbsent() {
        let state = SelectionModeState<UUID>()
        let id = UUID()

        state.toggle(id)

        #expect(state.isSelected(id))
        #expect(state.count == 1)
    }

    @Test("toggle removes item when present")
    func toggle_removesWhenPresent() {
        let state = SelectionModeState<UUID>()
        let id = UUID()

        state.toggle(id)
        state.toggle(id)

        #expect(!state.isSelected(id))
        #expect(state.isEmpty)
    }

    @Test("enterSelectionMode sets isSelecting to true")
    func enterSelectionMode_setsIsSelectingTrue() {
        let state = SelectionModeState<UUID>()

        state.enterSelectionMode()

        #expect(state.isSelecting)
    }

    @Test("exitSelectionMode clears selection and disables mode")
    func exitSelectionMode_clearsAndDisables() {
        let state = SelectionModeState<UUID>()
        let id = UUID()

        state.enterSelectionMode()
        state.toggle(id)
        state.exitSelectionMode()

        #expect(!state.isSelecting)
        #expect(state.isEmpty)
    }

    @Test("selectAll merges items into selection")
    func selectAll_mergesItems() {
        let state = SelectionModeState<String>()

        let items = [IdentifiableItem(id: "a"), IdentifiableItem(id: "b"), IdentifiableItem(id: "c")]
        state.selectAll(items)

        #expect(state.count == 3)
        #expect(state.isSelected("a"))
        #expect(state.isSelected("b"))
        #expect(state.isSelected("c"))
    }

    @Test("selectAll preserves existing selection")
    func selectAll_preservesExistingSelection() {
        let state = SelectionModeState<String>()
        state.toggle("existing")

        let items = [IdentifiableItem(id: "new")]
        state.selectAll(items)

        #expect(state.count == 2)
        #expect(state.isSelected("existing"))
        #expect(state.isSelected("new"))
    }

    @Test("deselectAll clears without exiting mode")
    func deselectAll_clearsWithoutExitingMode() {
        let state = SelectionModeState<UUID>()
        let id = UUID()

        state.enterSelectionMode()
        state.toggle(id)
        state.deselectAll()

        #expect(state.isSelecting)
        #expect(state.isEmpty)
    }

    @Test("selectAll with duplicate IDs, then deselectAll, then exit")
    func selectAllWithDuplicates_thenDeselectAll_thenExit() {
        let state = SelectionModeState<String>()
        let items = [IdentifiableItem(id: "b"), IdentifiableItem(id: "c"), IdentifiableItem(id: "b")]

        state.enterSelectionMode()
        state.toggle("a")

        state.selectAll(items)
        #expect(state.isSelecting)
        #expect(state.selectedIds == ["a", "b", "c"])
        #expect(state.count == 3)

        state.deselectAll()
        #expect(state.isSelecting)
        #expect(state.selectedIds.isEmpty)

        state.exitSelectionMode()
        #expect(!state.isSelecting)
        #expect(state.selectedIds.isEmpty)
    }

    @Test("toggling the final item off leaves the mode active")
    func togglingFinalItemOff_leavesModeActive() {
        let state = SelectionModeState<String>()

        state.enterSelectionMode()
        state.toggle("a")
        state.toggle("a")

        #expect(state.isSelecting)
        #expect(state.selectedIds.isEmpty)
    }

    @Test("removing IDs of deleted items leaves the mode unchanged")
    func removingDeletedIDs_leavesModeUnchanged() {
        let state = SelectionModeState<String>()
        let remaining = [IdentifiableItem(id: "a")]

        state.enterSelectionMode()
        state.toggle("a")
        state.toggle("b")
        state.selectedIds.formIntersection(remaining.map(\.id))

        #expect(state.isSelecting)
        #expect(state.selectedIds == ["a"])
    }

    @Test("toggleSelectionMode switches on then off")
    func toggleSelectionMode_switchesOnThenOff() {
        let state = SelectionModeState<UUID>()

        state.toggleSelectionMode()
        #expect(state.isSelecting)

        state.toggleSelectionMode()
        #expect(!state.isSelecting)
    }

    @Test("isSelected returns false for unknown IDs")
    func isSelected_returnsFalseForUnknownIDs() {
        let state = SelectionModeState<UUID>()
        #expect(!state.isSelected(UUID()))
    }

    @Test("count and isEmpty reflect selection state")
    func countAndIsEmpty_reflectSelectionState() {
        let state = SelectionModeState<UUID>()

        #expect(state.isEmpty)
        #expect(state.isEmpty)

        let id1 = UUID()
        let id2 = UUID()
        state.toggle(id1)
        state.toggle(id2)

        #expect(state.count == 2)
        #expect(!state.isEmpty)
    }

    @Test("works with String ID type")
    func worksWithStringIDType() {
        let state = SelectionModeState<String>()

        state.toggle("hello")
        #expect(state.isSelected("hello"))
        #expect(state.count == 1)

        state.toggle("hello")
        #expect(!state.isSelected("hello"))
    }

    @Test("works with Int ID type")
    func worksWithIntIDType() {
        let state = SelectionModeState<Int>()

        state.toggle(42)
        #expect(state.isSelected(42))

        state.toggle(42)
        #expect(!state.isSelected(42))
    }
}

// MARK: - IdentifiableItem

private struct IdentifiableItem: Identifiable, Sendable {
    let id: String
}
