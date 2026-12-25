import Foundation

enum MediaItemKind: String, Hashable, Codable {
    case movie
    case series
    case season
    case episode
    case other

    var artworkStyle: MediaArtworkStyle {
        switch self {
        case .movie, .series, .season:
            return .poster
        case .episode, .other:
            return .landscape
        }
    }

    var isPlayable: Bool {
        switch self {
        case .movie, .episode, .other:
            return true
        case .series, .season:
            return false
        }
    }
}

struct MediaItem: Hashable, Identifiable, Codable {
    let providerID: MediaProviderID
    let serverID: String
    let id: String
    let title: String
    let kind: MediaItemKind
    let synopsis: String
    let addedAt: Int?
    let releasedAt: Int?
    let year: Int?
    let durationMilliseconds: Int?
    let contentRating: String?
    let tmdbID: String?
    let isWatched: Bool
    let progress: Double?
    let resumeOffsetMilliseconds: Int?
    let artwork: MediaArtworkSet
    let detailSections: [MediaItemDetailSection]?
    var lastPlayedAt: Int? = nil

    var playbackID: MediaPlaybackID? {
        guard kind.isPlayable else { return nil }
        return MediaPlaybackID(providerID: providerID, itemID: id)
    }

    var artworkURL: URL? {
        artwork.url(for: kind.artworkStyle)
    }

    var backdropURL: URL? {
        artwork.backdropURL ?? artwork.landscapeURL ?? artwork.thumbnailURL
    }

    var runtimeText: String? {
        durationMilliseconds.map(Self.durationText)
    }

    var remainingText: String? {
        guard hasResume, let durationMilliseconds, let resumeOffsetMilliseconds, durationMilliseconds > resumeOffsetMilliseconds else {
            return nil
        }
        return "\(Self.durationText(durationMilliseconds - resumeOffsetMilliseconds)) left"
    }

    var factsLine: [String] {
        [year.map(String.init), contentRating, kind.isPlayable ? runtimeText : nil].compactMap { $0 }
    }

    nonisolated private static func durationText(_ milliseconds: Int) -> String {
        let minutes = milliseconds / 60_000
        guard minutes > 0 else { return "<1m" }

        let hours = minutes / 60
        let remainingMinutes = minutes % 60

        if hours == 0 {
            return "\(minutes)m"
        }

        if remainingMinutes == 0 {
            return "\(hours)h"
        }

        return "\(hours)h \(remainingMinutes)m"
    }

    func libraryTileSubtitle(showsAddedAt: Bool) -> String? {
        guard showsAddedAt, let addedAt else {
            return kind.isPlayable ? runtimeText : year.map(String.init)
        }
        return Self.dateFormatter.string(from: Date(timeIntervalSince1970: TimeInterval(addedAt)))
    }

    var addedAtFormatted: String? {
        guard let addedAt else { return nil }
        return Self.dateFormatter.string(from: Date(timeIntervalSince1970: TimeInterval(addedAt)))
    }

    var releasedAtFormatted: String? {
        guard let releasedAt else { return nil }
        return Self.dateFormatter.string(from: Date(timeIntervalSince1970: TimeInterval(releasedAt)))
    }

    var hasResume: Bool {
        (resumeOffsetMilliseconds ?? 0) > 0 && !isWatched
    }

    var playButtonTitle: String {
        guard hasResume, let resumeOffsetMilliseconds else { return "Play" }

        let totalSeconds = resumeOffsetMilliseconds / 1_000
        let hours = totalSeconds / 3_600
        let minutes = totalSeconds % 3_600 / 60
        let seconds = totalSeconds % 60
        let timestamp = hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, seconds)
            : String(format: "%d:%02d", minutes, seconds)
        return "Resume at \(timestamp)"
    }

    func quickPlayItem(from orderedDescendants: [MediaItem]) -> MediaItem? {
        if kind.isPlayable {
            return self
        }

        guard kind == .series else { return nil }
        return orderedDescendants.first { $0.kind == .episode && !$0.isWatched }
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    func settingWatchStatus(_ isWatched: Bool) -> MediaItem {
        applyingWatchStats(isWatched: isWatched, progress: isWatched ? 1 : nil, resumeOffsetMilliseconds: nil)
    }

    func applyingPlaybackProgress(
        time: Int,
        duration: Int?,
        isStopped: Bool = false,
        at date: Date = Date()
    ) -> MediaItem {
        guard kind.isPlayable, !isWatched, time >= 0 else { return self }

        let playbackDuration = (duration ?? 0) > 0 ? duration : durationMilliseconds
        let playbackProgress = time == 0
            ? nil
            : playbackDuration.flatMap {
                $0 > 0 ? min(max(Double(time) / Double($0), 0), 1) : nil
            } ?? progress

        if isStopped, let playbackDuration, let playbackProgress {
            switch providerID {
            case .plex where playbackProgress >= 0.9:
                return settingWatchStatus(true)
            case .jellyfin where playbackProgress < 0.05:
                return settingWatchStatus(false)
            case .jellyfin where playbackProgress > 0.9
                || time >= playbackDuration - 1_000
                || playbackDuration < 300_000:
                return settingWatchStatus(true)
            case .plex, .jellyfin:
                break
            }
        }

        var updated = applyingWatchStats(
            isWatched: false,
            progress: playbackProgress,
            resumeOffsetMilliseconds: time > 0 ? time : nil
        )
        if time > 0, time != resumeOffsetMilliseconds {
            updated.lastPlayedAt = Int(date.timeIntervalSince1970)
        }
        return updated
    }

    func applyingWatchStats(
        isWatched: Bool,
        progress: Double?,
        resumeOffsetMilliseconds: Int?
    ) -> MediaItem {
        MediaItem(
            providerID: providerID,
            serverID: serverID,
            id: id,
            title: title,
            kind: kind,
            synopsis: synopsis,
            addedAt: addedAt,
            releasedAt: releasedAt,
            year: year,
            durationMilliseconds: durationMilliseconds,
            contentRating: contentRating,
            tmdbID: tmdbID,
            isWatched: isWatched,
            progress: progress,
            resumeOffsetMilliseconds: resumeOffsetMilliseconds,
            artwork: artwork,
            detailSections: detailSections,
            lastPlayedAt: lastPlayedAt
        )
    }

    func withAddedAt(_ addedAt: Int?) -> MediaItem {
        MediaItem(
            providerID: providerID,
            serverID: serverID,
            id: id,
            title: title,
            kind: kind,
            synopsis: synopsis,
            addedAt: addedAt,
            releasedAt: releasedAt,
            year: year,
            durationMilliseconds: durationMilliseconds,
            contentRating: contentRating,
            tmdbID: tmdbID,
            isWatched: isWatched,
            progress: progress,
            resumeOffsetMilliseconds: resumeOffsetMilliseconds,
            artwork: artwork,
            detailSections: detailSections,
            lastPlayedAt: lastPlayedAt
        )
    }

    func withReleasedAt(_ releasedAt: Int?) -> MediaItem {
        MediaItem(
            providerID: providerID,
            serverID: serverID,
            id: id,
            title: title,
            kind: kind,
            synopsis: synopsis,
            addedAt: addedAt,
            releasedAt: releasedAt,
            year: year,
            durationMilliseconds: durationMilliseconds,
            contentRating: contentRating,
            tmdbID: tmdbID,
            isWatched: isWatched,
            progress: progress,
            resumeOffsetMilliseconds: resumeOffsetMilliseconds,
            artwork: artwork,
            detailSections: detailSections,
            lastPlayedAt: lastPlayedAt
        )
    }

    static func derivedWatchStats(fromLeaves leaves: [MediaItem]) -> (isWatched: Bool, progress: Double?) {
        guard !leaves.isEmpty else { return (false, nil) }

        let watched = leaves.filter(\.isWatched).count
        let progress = leaves.reduce(0.0) { total, item in
            total + (item.isWatched ? 1 : ((item.progress ?? 0) > 0 || (item.resumeOffsetMilliseconds ?? 0) > 0 ? 0.5 : 0))
        }
        if progress == 0 {
            return (false, nil)
        }
        if watched == leaves.count {
            return (true, nil)
        }
        return (false, progress / Double(leaves.count))
    }

    func applyingLatestEpisodeAddedAt(from episodes: [MediaItem]) -> MediaItem {
        guard kind == .series else { return self }
        let latestAddedAt = episodes
            .filter { $0.kind == .episode }
            .compactMap(\.addedAt)
            .max()
        return withAddedAt(latestAddedAt)
    }

    func usingCachedSeriesAddedAt(from cachedItem: MediaItem?) -> MediaItem {
        guard kind == .series else { return self }
        return withAddedAt(cachedItem?.addedAt)
    }
}

struct MediaItemDetailSection: Hashable, Codable, Identifiable {
    let title: String
    let rows: [Row]

    var id: String { title }

    struct Row: Hashable, Codable, Identifiable {
        let label: String
        let value: String

        var id: String { "\(label):\(value)" }
    }
}

extension Optional where Wrapped == String {
    var appSynopsis: String {
        self?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }
}
