import Foundation

enum LaneColor: String, Codable, CaseIterable {
    case wt, rd, gl, bl

    var displayName: String {
        switch self {
        case .wt: return "wit"
        case .rd: return "rood"
        case .gl: return "geel"
        case .bl: return "blauw"
        }
    }
}

struct Skater: Identifiable, Hashable, Codable {
    let id: String
    let bib: String
    let name: String
    let category: String
    let club: String?
    let personalRecord: String?
    let seasonTime: String?
    let resultTime: String?
    let lane: LaneColor
}

struct Heat: Identifiable, Hashable, Codable {
    let id: String
    let number: Int
    let event: String
    let eventIndex: Int
    let skaters: [Skater]
}

struct StartList: Codable {
    let title: String
    let venue: String?
    let date: String?
    let hasClubColumn: Bool
    let heats: [Heat]

    var skaters: [Skater] {
        heats.flatMap(\.skaters)
    }

    var clubs: [String] {
        Array(Set(skaters.compactMap(\.club))).sorted()
    }
}

enum FilterMode: String, CaseIterable, Identifiable {
    case all = "Alle"
    case selected = "Mijn selectie"
    case club = "Club"
    case selectedOrClub = "Selectie + club"

    var id: String { rawValue }
}
