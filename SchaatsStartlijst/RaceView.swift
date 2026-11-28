import SwiftUI

struct RaceView: View {
    @ObservedObject var store: StartListStore
    let onEditSelection: () -> Void

    var body: some View {
        List {
            Section {
                if let startList = store.startList {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(startList.title).font(.headline)
                        if let venue = startList.venue { Text(venue).font(.subheadline).foregroundStyle(.secondary) }
                        if let date = startList.date { Text(date).font(.subheadline).foregroundStyle(.secondary) }
                    }
                    .padding(.vertical, 4)
                }
            }

            Section {
                Picker("Weergave", selection: $store.filterMode) {
                    ForEach(FilterMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.menu)

                if store.filterMode == .club || store.filterMode == .selectedOrClub {
                    if store.startList?.hasClubColumn == true {
                        Picker("Club", selection: $store.selectedClub) {
                            Text("Kies een club").tag(String?.none)
                            ForEach(store.startList?.clubs ?? [], id: \.self) { club in
                                Text(club).tag(String?.some(club))
                            }
                        }
                    } else {
                        Label("Deze PDF bevat geen clubkolom.", systemImage: "info.circle")
                            .foregroundStyle(.secondary)
                    }
                }

                if store.filterMode == .selectedOrClub {
                    Text("Een schaatser is zichtbaar als die in Mijn selectie staat óf bij de gekozen club hoort.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Label("Mijn selectie", systemImage: "checkmark.circle.fill")
                    Spacer()
                    Text("\(store.selectedIDs.count)")
                        .foregroundStyle(.secondary)
                    Button("Bewerken") { onEditSelection() }
                        .buttonStyle(.borderless)
                }
            }

            if store.visibleHeats().isEmpty {
                ContentUnavailableView("Geen schaatsers", systemImage: "magnifyingglass", description: Text("Pas de filters aan of voeg schaatsers toe aan Mijn selectie."))
            } else {
                ForEach(store.visibleHeats()) { heat in
                    Section(heat.event + " · rit " + String(heat.number)) {
                        ForEach(heat.skaters) { skater in
                            SkaterRow(skater: skater, isSelected: store.selectedIDs.contains(skater.id)) {
                                store.toggleSelection(skater)
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

private struct SkaterRow: View {
    let skater: Skater
    let isSelected: Bool
    let toggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: toggle) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? .tint : .secondary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 3) {
                Text(skater.name).font(.body.weight(.semibold))
                HStack(spacing: 8) {
                    Text("\(skater.lane.rawValue) · #\(skater.bib)")
                    Text(skater.category)
                    if let club = skater.club, !club.isEmpty { Text(club) }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 2) {
                if let pr = skater.personalRecord { Text("PR \(pr)") }
                if let st = skater.seasonTime { Text("ST \(st)") }
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 3)
    }
}
