import Foundation
import XCTest
@testable import FreyaPlayerCore

final class ContinueWatchingTests: XCTestCase {
    @MainActor
    func testListsStartedItemsFromEveryLibraryMostRecentlyPlayedFirst() {
        let cache = makeCache(
            items: [
                started("movie", title: "Arrival", lastPlayedAt: 200),
                makeMediaItem(id: "unstarted"),
                makeMediaItem(id: "watched", isWatched: true, resumeOffsetMilliseconds: 1_000),
                makeMediaItem(id: "series", title: "Dark", kind: .series),
                makeMediaItem(id: "season", title: "Season 1", kind: .season),
                started("episode", title: "Secrets", kind: .episode, lastPlayedAt: 300),
                started("undated", title: "Zodiac", lastPlayedAt: nil),
                started("hidden", title: "Hidden", lastPlayedAt: 400),
            ],
            libraryItemIDs: [
                "movies": ["movie", "unstarted", "watched", "undated"],
                "shows": ["series"],
                "private": ["hidden"],
            ],
            childItemIDs: ["series": ["season"], "season": ["episode"]]
        )

        let items = cache.continueWatchingItems(in: ["movies", "shows"])

        XCTAssertEqual(items.map(\.item.id), ["episode", "movie", "undated"])
        XCTAssertEqual(items.map(\.title), ["Dark", "Arrival", "Zodiac"])
        XCTAssertEqual(items.map(\.subtitle), ["45m left · Secrets", "45m left · 2026", "45m left · 2026"])
    }

    @MainActor
    func testRepeatedItemsAppearOnceAndTheLimitKeepsTheMostRecent() {
        let cache = makeCache(
            items: (1 ... 4).map { (index: Int) in started("\(index)", title: "Movie \(index)", lastPlayedAt: index) },
            libraryItemIDs: ["one": ["1", "2", "3"], "two": ["3", "4"]]
        )

        XCTAssertEqual(cache.continueWatchingItems(in: ["one", "two"]).map(\.item.id), ["4", "3", "2", "1"])
        XCTAssertEqual(cache.continueWatchingItems(in: ["one", "two"], limit: 2).map(\.item.id), ["4", "3"])
        XCTAssertTrue(cache.continueWatchingItems(in: []).isEmpty)
    }

    @MainActor
    func testPlaybackMovesItemsToTheFrontAndFinishingRemovesThem() {
        let cache = makeCache(
            items: [
                started("first", title: "First", lastPlayedAt: 200),
                started("second", title: "Second", lastPlayedAt: 100),
            ],
            libraryItemIDs: ["movies": ["first", "second"]]
        )

        cache.updatePlaybackProgress(for: "second", time: 1_800_000, duration: nil, isStopped: false)
        XCTAssertEqual(cache.continueWatchingItems(in: ["movies"]).map(\.item.id), ["second", "first"])

        _ = cache.applyOptimisticWatchStatus(for: "second", isWatched: true)
        XCTAssertEqual(cache.continueWatchingItems(in: ["movies"]).map(\.item.id), ["first"])
    }

    func testUsesWideArtworkForMoviesAndStillsForEpisodes() {
        let artwork = MediaArtworkSet(
            posterURL: nil,
            thumbnailURL: URL(string: "https://example.com/thumbnail"),
            landscapeURL: nil,
            backdropURL: URL(string: "https://example.com/backdrop")
        )
        let movie = started("movie", title: "Movie", lastPlayedAt: 1, artwork: artwork)
        let episode = started("episode", title: "Episode", kind: .episode, lastPlayedAt: 1, artwork: artwork)

        XCTAssertEqual(ContinueWatchingItem(item: movie, seriesTitle: nil).artworkURL, artwork.backdropURL)
        XCTAssertEqual(ContinueWatchingItem(item: episode, seriesTitle: "Show").artworkURL, artwork.thumbnailURL)
        XCTAssertNotEqual(ContinueWatchingItem(item: movie, seriesTitle: nil).id, movie.id)
    }

    private func started(
        _ id: String,
        title: String,
        kind: MediaItemKind = .movie,
        lastPlayedAt: Int?,
        artwork: MediaArtworkSet? = nil
    ) -> MediaItem {
        makeMediaItem(
            id: id,
            title: title,
            kind: kind,
            durationMilliseconds: 3_600_000,
            progress: 0.25,
            resumeOffsetMilliseconds: 900_000,
            lastPlayedAt: lastPlayedAt,
            artwork: artwork
        )
    }

    @MainActor
    private func makeCache(
        items: [MediaItem],
        libraryItemIDs: [String: [String]],
        childItemIDs: [String: [String]] = [:]
    ) -> LibraryCache {
        let snapshot = LibraryCacheSnapshot(
            itemsByID: Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) }),
            libraryItemIDs: libraryItemIDs,
            childItemIDs: childItemIDs
        )
        return LibraryCache(
            storage: LibraryCacheStorage(load: { snapshot }, save: { _ in }, clear: {}, sizeBytes: { 0 })
        )
    }
}
