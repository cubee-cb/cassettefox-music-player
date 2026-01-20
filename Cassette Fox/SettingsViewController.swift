//
//  SettingsViewController.swift
//  Cassette Fox
//
//  Created by Curin on 21/9/2025.
//

import UIKit

class SettingsViewController: UIViewController, SettingsManagerDelegate {

    @IBOutlet weak var libraryFolderButton: UIButton!
    
    @IBOutlet weak var loopSwitch: UISwitch!
    @IBOutlet weak var shuffleSwitch: UISwitch!
    @IBOutlet weak var autoplaySwitch: UISwitch!

    weak var libraryManagerDelegate: LibraryManagerDelegate?
    weak var settingsManagerDelegate: SettingsManagerDelegate?

    var settingsPassthrough: Settings?

    override func viewDidLoad() {
        super.viewDidLoad()

        applyUIFromSettings(settingsPassthrough)

    }
    
    @IBAction func loopSwitchChanged(_ sender: UISwitch) {
        if let settings = settingsPassthrough {
            settings.looping = !settings.looping
        }

        applyUIFromSettings(settingsPassthrough)
        updateSettingsFile()
    }

    @IBAction func shuffleSwitchChanged(_ sender: UISwitch) {
        if let settings = settingsPassthrough {
            settings.shuffle = !settings.shuffle
        }

        applyUIFromSettings(settingsPassthrough)
        updateSettingsFile()
    }

    @IBAction func autoplaySwitchChanged(_ sender: UISwitch) {
        if let settings = settingsPassthrough {
            settings.autoPlay = !settings.autoPlay
        }

        applyUIFromSettings(settingsPassthrough)
        updateSettingsFile()
    }

    func changePlaylistFolder(_ playlistFolder: String) {
        if let settings = settingsPassthrough {
            settings.libraryFolder = playlistFolder
        }

        if let libraryManager = libraryManagerDelegate {
            libraryManager.refreshPlaylist()
        }

        applyUIFromSettings(settingsPassthrough)
        updateSettingsFile()
    }

    func updateSettingsFile() {
        if let settingsManager = settingsManagerDelegate {
            settingsManager.updateSettingsFile()
        }
    }

    func applyUIFromSettings(_ settings: Settings?) {
        var enableUI = false

        if let settings = settingsPassthrough {
            libraryFolderButton.setTitle(settings.libraryFolder, for: .normal)

            loopSwitch.setOn(settings.looping, animated: false)
            shuffleSwitch.setOn(settings.shuffle, animated: false)
            autoplaySwitch.setOn(settings.autoPlay, animated: false)

            enableUI = true

        }

        libraryFolderButton.isEnabled = enableUI
        loopSwitch.isEnabled = enableUI
        shuffleSwitch.isEnabled = enableUI
        autoplaySwitch.isEnabled = enableUI

        // force disable song progression controls when the current song is set to looping
        if let settings = settings, settings.looping {
            shuffleSwitch.isEnabled = false
            autoplaySwitch.isEnabled = false
        }

        // force disable shuffle if autoplay is disabled
        if let settings = settings, !settings.autoPlay {
            shuffleSwitch.isEnabled = false
        }
    }

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "playlistSegue" {
            let destination = segue.destination as! PlaylistSelectTableViewController

            destination.settingsManagerDelegate = self

        }
    }
}
