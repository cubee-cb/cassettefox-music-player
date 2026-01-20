//
//  SongMeta.swift
//  Cassette Fox
//
//  Created by Curin on 22/10/2025.
//

import Foundation

// this is a class so that it is a REFERENCE type, such that currentlyPlayingSong isn't a *copy of*, rather a *reference to*, the one in the library
class SongMeta: Codable, Comparable {
    
    var fileURL: URL? // URL to the file this metadata is for
    var displayName: String // folder to read audio files from

    var composers: [String] // loop the current song
    var youtubeID: String? // youtube id to get api data from, e.g. "qbnt_vmk4fU"

    var coverURL: URL? // URL of the cover image to use for this song

    var showInLibrary: Bool = true

    init(fileURL: URL, displayName: String) {
        self.fileURL = fileURL
        self.displayName = displayName
        self.composers = []
    }

    convenience init(fileURL: URL, displayName: String, youtubeID: String) {
        self.init(fileURL: fileURL, displayName: displayName)
        self.youtubeID = youtubeID
    }

    // comparison functions for sorting; display name order
    static func < (lhs: SongMeta, rhs: SongMeta) -> Bool {
        lhs.displayName < rhs.displayName
    }
    
    // comparison function for checking similarity; same url
    static func == (lhs: SongMeta, rhs: SongMeta) -> Bool {
        lhs.fileURL == rhs.fileURL
    }

    // specify which keys get encoded
    private enum CodingKeys: String, CodingKey {
        case displayName, composers, youtubeID, showInLibrary
    }

}
