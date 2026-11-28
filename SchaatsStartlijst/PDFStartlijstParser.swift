import Foundation
import PDFKit

struct PDFStartlijstParser {
    private let laneRegex = try! NSRegularExpression(pattern: #"^\s*(wt|rd|gl|bl)\s+(\d+)\s+(.+?)\s+(DP[A-F]|HP[A-F])\s+(.*)$"#)
    private let eventRegex = try! NSRegularExpression(pattern: #"^\s*(\d+)\.\s+(.+)$"#)

    func parse(url: URL) throws -> StartList {
        guard let document = PDFDocument(url: url) else {
            throw ParserError.couldNotOpenPDF
        }

        var lines: [String] = []
        for index in 0..<document.pageCount {
            if let text = document.page(at: index)?.string {
                lines.append(contentsOf: text.components(separatedBy: .newlines))
            }
        }

        let title = firstMeaningfulLine(in: lines) ?? url.deletingPathExtension().lastPathComponent
        let venue = lines.first(where: { $0.contains(" - ") && !$0.contains("Datum") })?.trimmingCharacters(in: .whitespacesAndNewlines)
        let date = lines.first(where: { $0.trimmingCharacters(in: .whitespacesAndNewlines).range(of: #"^\d{1,2} [A-Za-z]+ \d{4}$"#, options: .regularExpression) != nil })?.trimmingCharacters(in: .whitespacesAndNewlines)

        var currentEvent = "Startlijst"
        var rows: [ParsedRow] = []
        var currentHeat: Int?
        var eventIndex = 0
        var clubDetected = false

        for rawLine in lines {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty { continue }

            if line.localizedCaseInsensitiveContains("club") && line.localizedCaseInsensitiveContains("naam") {
                clubDetected = true
            }

            if let eventMatch = firstMatch(eventRegex, in: line),
               let numberText = capture(eventMatch, in: line, group: 1),
               Int(numberText) != nil,
               !line.localizedCaseInsensitiveContains("datum") {
                currentEvent = capture(eventMatch, in: line, group: 2) ?? line
                eventIndex += 1
                currentHeat = nil
                continue
            }

            if let heatNumber = Int(line), line.count <= 3 {
                currentHeat = heatNumber
                if let lastIndex = rows.indices.last {
                    rows[lastIndex].heat = heatNumber
                    rows[lastIndex].event = currentEvent
                    rows[lastIndex].eventIndex = eventIndex
                }
                continue
            }

            guard let match = firstMatch(laneRegex, in: line) else { continue }
            let lane = LaneColor(rawValue: capture(match, in: line, group: 1) ?? "wt") ?? .wt
            let bib = capture(match, in: line, group: 2) ?? ""
            let name = (capture(match, in: line, group: 3) ?? "").trimmingCharacters(in: .whitespaces)
            let category = capture(match, in: line, group: 4) ?? ""
            let tail = (capture(match, in: line, group: 5) ?? "").trimmingCharacters(in: .whitespaces)

            let numbers = tail.matches(of: #"\d{1,2}\.\d{2}"#).map { String($0.0) }
            let firstNumberRange = tail.range(of: #"\d{1,2}\.\d{2}"#, options: .regularExpression)
            let possibleClub = firstNumberRange.map { String(tail[..<$0.lowerBound]).trimmingCharacters(in: .whitespaces) }
            let club = possibleClub?.isEmpty == false ? possibleClub : nil

            if club != nil { clubDetected = true }

            rows.append(ParsedRow(
                bib: bib,
                name: name,
                category: category,
                club: club,
                personalRecord: numbers.indices.contains(0) ? numbers[0] : nil,
                seasonTime: numbers.indices.contains(1) ? numbers[1] : nil,
                resultTime: numbers.indices.contains(2) ? numbers[2] : nil,
                lane: lane,
                heat: currentHeat,
                event: currentEvent,
                eventIndex: eventIndex
            ))
        }

        let grouped = Dictionary(grouping: rows) { row in
            "\(row.eventIndex)-\(row.event)-\(row.heat ?? 0)"
        }

        var heats: [Heat] = []
        for group in grouped.values {
            guard let first = group.first else { continue }
            let sortedRows = group.sorted { $0.originalOrder < $1.originalOrder }
            let heatNumber = first.heat ?? 0
            let skaters = sortedRows.map { row in
                Skater(
                    id: stableID(bib: row.bib, name: row.name),
                    bib: row.bib,
                    name: row.name,
                    category: row.category,
                    club: row.club,
                    personalRecord: row.personalRecord,
                    seasonTime: row.seasonTime,
                    resultTime: row.resultTime,
                    lane: row.lane
                )
            }
            heats.append(Heat(
                id: "\(first.eventIndex)-\(heatNumber)-\(first.originalOrder)",
                number: heatNumber,
                event: first.event,
                eventIndex: first.eventIndex,
                skaters: skaters
            ))
        }

        heats.sort {
            if $0.eventIndex == $1.eventIndex { return $0.number < $1.number }
            return $0.eventIndex < $1.eventIndex
        }

        return StartList(title: title, venue: venue, date: date, hasClubColumn: clubDetected, heats: heats)
    }

    private func firstMeaningfulLine(in lines: [String]) -> String? {
        lines.first { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }?
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func firstMatch(_ regex: NSRegularExpression, in string: String) -> NSTextCheckingResult? {
        let range = NSRange(string.startIndex..<string.endIndex, in: string)
        return regex.firstMatch(in: string, range: range)
    }

    private func capture(_ match: NSTextCheckingResult, in string: String, group: Int) -> String? {
        guard group < match.numberOfRanges else { return nil }
        let range = match.range(at: group)
        guard range.location != NSNotFound, let swiftRange = Range(range, in: string) else { return nil }
        return String(string[swiftRange])
    }

    private func stableID(bib: String, name: String) -> String {
        "\(bib)-\(name)".lowercased()
    }

    private struct ParsedRow {
        let bib: String
        let name: String
        let category: String
        let club: String?
        let personalRecord: String?
        let seasonTime: String?
        let resultTime: String?
        let lane: LaneColor
        var heat: Int?
        var event: String
        var eventIndex: Int
        let originalOrder: Int

        init(bib: String, name: String, category: String, club: String?, personalRecord: String?, seasonTime: String?, resultTime: String?, lane: LaneColor, heat: Int?, event: String, eventIndex: Int) {
            self.bib = bib
            self.name = name
            self.category = category
            self.club = club
            self.personalRecord = personalRecord
            self.seasonTime = seasonTime
            self.resultTime = resultTime
            self.lane = lane
            self.heat = heat
            self.event = event
            self.eventIndex = eventIndex
            self.originalOrder = ParsedRow.counter
            ParsedRow.counter += 1
        }

        private static var counter = 0
    }

    enum ParserError: LocalizedError {
        case couldNotOpenPDF
        var errorDescription: String? { "De PDF kon niet worden geopend." }
    }
}
