//
//  Settings.swift
//  Cassette Fox
//
//  Created by Curin on 18/10/2025.
//

import Foundation

class Settings: Codable { // Decodable
    static var metadataFolder = ".metadata" // folder to store metadata for songs
    static var composersFile = ".composers.json" // file to save composers in
    static var settingsFile = "config.json" // file to store app settings and small data

    var version = 1 // version of the settings file; increment when breaking changes occur

    var libraryFolder = "Default Library" // folder to read audio files from
    var looping = false // loop the current song
    var shuffle = false // next song is random
    var autoPlay = true // automatically go to the next song

    var lastPlayingSongTitle: String = ""

}
