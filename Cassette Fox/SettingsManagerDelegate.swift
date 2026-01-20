//
//  SettingsManagerDelegate.swift
//  Cassette Fox
//
//  Created by Curin on 27/10/2025.
//

import Foundation


protocol SettingsManagerDelegate: AnyObject {

    func updateSettingsFile()
    func changePlaylistFolder(_ playlistFolder: String)
    
}
