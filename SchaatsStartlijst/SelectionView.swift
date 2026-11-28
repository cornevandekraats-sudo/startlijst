import SwiftUI

struct SelectionView: View {
    @ObservedObject var store: StartListStore
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""

    private var filteredSkaters: [Skater] {
        let all = store.startList?.skaters ?? []
        guard !search.isEmpty else { return all }
        return all.filter {
            $0.name.localizedCaseInsensitiveContains(search) ||
            $0.bib.localizedCaseInsensitiveContains(search) ||
            ($0.club?.localizedCaseInsensitiveContains(search) ?? false)
        }
    }

    var body: some View {
        NavigationStack {
            List(filteredSkaters) { skater in
                Button {
                    store.toggleSelection(skater)
                } label: {
                    HStack {
                        Image(systemName: store.selectedIDs.contains(skater.id) ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(store.selectedIDs.contains(skater.id) ? .tint : .secondary)
                        VStack(alignment: .leading) {
                            Text(skater.name).foregroundStyle(.primary)
                            Text("#\(skater.bib) · \(skater.category)" + (skater.club.map { " · \($0)" } ?? ""))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                }
            }
            .searchable(text: $search, prompt: "Zoek naam, nummer of club")
            .navigationTitle("Mijn selectie (\(store.selectedIDs.count))")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Wis alles") { store.clearSelection() }
                        .disabled(store.selectedIDs.isEmpty)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Klaar") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}
