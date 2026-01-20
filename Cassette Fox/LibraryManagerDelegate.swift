//
//  LibraryManagerDelegate.swift
//  Cassette Fox
//
//  Created by Curin on 22/10/2025.
//

import UIKit

protocol LibraryManagerDelegate: AnyObject {

    // composer management
    func addComposerToSong(composer: String) -> [String]?
    func removeComposerFromSong(composer: String) -> [String]?
    func getSelectedComposers() -> [String]?
    func getAllComposers() -> [String]
    func removeAllOccurencesOf(composer: String)

    func addComposerToFilter(composer: String) -> [String]?
    func removeComposerFromFilter(composer: String) -> [String]?

    func refreshPlaylist()

    


}
