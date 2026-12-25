import Foundation

struct ContinueWatchingItem: Hashable, Identifiable {
    static let artworkStyle = MediaArtworkStyle.landscape

    let item: MediaItem
    let seriesTitle: String?

    var id: String { "continue-watching:\(item.id)" }

    var title: String {
        seriesTitle ?? item.title
    }

    var subtitle: String {
        [item.remainingText, seriesTitle == nil ? item.year.map(String.init) : item.title]
            .compactMap { $0 }
            .joined(separator: " · ")
    }

    var artworkURL: URL? {
        item.kind == .movie ? item.artwork.widescreenURL : item.artwork.url(for: Self.artworkStyle)
    }
}

extension LibraryCache {
    func continueWatchingItems(in libraryIDs: [String], limit: Int = 20) -> [ContinueWatchingItem] {
        var visitedItemIDs = Set<String>()
        var items: [ContinueWatchingItem] = []

        func visit(_ itemID: String, seriesTitle: String?) {
            guard visitedItemIDs.insert(itemID).inserted, let item = snapshot.itemsByID[itemID] else { return }

            if item.kind.isPlayable {
                if item.hasResume {
                    items.append(ContinueWatchingItem(item: item, seriesTitle: seriesTitle))
                }
                return
            }

            for childID in snapshot.childItemIDs[itemID] ?? [] {
                visit(childID, seriesTitle: item.kind == .series ? item.title : seriesTitle)
            }
        }

        for libraryID in libraryIDs {
            for itemID in snapshot.libraryItemIDs[libraryID] ?? [] {
                visit(itemID, seriesTitle: nil)
            }
        }

        let sortedItems = items.sorted { lhs, rhs in
            let lhsPlayedAt = lhs.item.lastPlayedAt ?? .min
            let rhsPlayedAt = rhs.item.lastPlayedAt ?? .min
            if lhsPlayedAt != rhsPlayedAt {
                return lhsPlayedAt > rhsPlayedAt
            }
            return lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
        }
        return Array(sortedItems.prefix(limit))
    }
}
