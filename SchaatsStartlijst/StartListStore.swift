import Foundation
import SwiftUI

@MainActor
final class StartListStore: ObservableObject {
    @Published var startList: StartList?
    @Published var selectedIDs: Set<String> = []
    @Published var selectedClub: String?
    @Published var filterMode: FilterMode = .all
    @Published var errorMessage: String?
    @Published var sourceFileName: String?

    private let parser = PDFStartlijstParser()
    private let selectionStoreKey = "savedSelections.v1"

    func load(url: URL) {
        do {
            let list = try parser.parse(url: url)
            startList = list
            sourceFileName = url.lastPathComponent
            selectedClub = nil
            filterMode = .all
            selectedIDs = loadSavedSelection(for: selectionKey(list: list, fileName: sourceFileName ?? ""))
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleSelection(_ skater: Skater) {
        if selectedIDs.contains(skater.id) {
            selectedIDs.remove(skater.id)
        } else {
            selectedIDs.insert(skater.id)
        }
        persistSelection()
    }

    func clearSelection() {
        selectedIDs.removeAll()
        persistSelection()
    }

    func isVisible(_ skater: Skater) -> Bool {
        switch filterMode {
        case .all:
            return true
        case .selected:
            return selectedIDs.contains(skater.id)
        case .club:
            guard let club = selectedClub else { return true }
            return skater.club == club
        case .selectedOrClub:
            let selected = selectedIDs.contains(skater.id)
            let clubMatch = selectedClub.map { skater.club == $0 } ?? false
            return selected || clubMatch
        }
    }

    func visibleHeats() -> [Heat] {
        guard let startList else { return [] }
        return startList.heats.compactMap { heat in
            let visible = heat.skaters.filter(isVisible)
            guard !visible.isEmpty else { return nil }
            return Heat(id: heat.id, number: heat.number, event: heat.event, eventIndex: heat.eventIndex, skaters: visible)
        }
    }

    private func selectionKey(list: StartList, fileName: String) -> String {
        let ids = list.skaters.map(\.id).sorted().joined(separator: "|")
        return "\(fileName)|\(ids)"
    }

    private func persistSelection() {
        guard let startList, let sourceFileName else { return }
        let key = selectionKey(list: startList, fileName: sourceFileName)
        var all = UserDefaults.standard.dictionary(forKey: selectionStoreKey) as? [String: [String]] ?? [:]
        all[key] = Array(selectedIDs)
        UserDefaults.standard.set(all, forKey: selectionStoreKey)
    }

    private func loadSavedSelection(for key: String) -> Set<String> {
        let all = UserDefaults.standard.dictionary(forKey: selectionStoreKey) as? [String: [String]] ?? [:]
        return Set(all[key] ?? [])
    }
}
