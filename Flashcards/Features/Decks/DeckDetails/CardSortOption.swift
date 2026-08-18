import Foundation

enum CardSortOption: String, CaseIterable, Identifiable {
    case progress
    case nameAscending
    case nameDescending

    var id: Self { self }

    var title: String {
        switch self {
        case .progress:
            "Progress"
        case .nameAscending:
            "Name A–Z"
        case .nameDescending:
            "Name Z–A"
        }
    }

    func sorted(_ cards: [Card]) -> [Card] {
        cards.sorted { lhs, rhs in
            switch self {
            case .progress:
                compareByProgress(lhs, rhs)
            case .nameAscending:
                compareByName(lhs, rhs, ascending: true)
            case .nameDescending:
                compareByName(lhs, rhs, ascending: false)
            }
        }
    }
}



private extension CardSortOption {
    
    func compareByProgress(_ lhs: Card, _ rhs: Card) -> Bool {
        let lhsRank = statusRank(for: lhs.progress.status)
        let rhsRank = statusRank(for: rhs.progress.status)

        if lhsRank != rhsRank {
            return lhsRank < rhsRank
        }

        if lhs.progress.completedIntervalCount != rhs.progress.completedIntervalCount {
            return lhs.progress.completedIntervalCount
                < rhs.progress.completedIntervalCount
        }

        if lhs.progress.isAwaitingRetry != rhs.progress.isAwaitingRetry {
            return lhs.progress.isAwaitingRetry
        }

        return compareByName(lhs, rhs, ascending: true)
    }

    func statusRank(for status: StudyStatus) -> Int {
        switch status {
        case .new:
            0
        case .inProgress:
            1
        case .mastered:
            2
        case .retired:
            3
        }
    }

    func compareByName(
        _ lhs: Card,
        _ rhs: Card,
        ascending: Bool
    ) -> Bool {
        let comparison = lhs.front.localizedStandardCompare(rhs.front)

        if comparison == .orderedSame {
            return lhs.id.uuidString < rhs.id.uuidString
        }

        return ascending
            ? comparison == .orderedAscending
            : comparison == .orderedDescending
    }
    
}
