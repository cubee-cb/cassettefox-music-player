//
//  LibraryViewController.swift
//  Cassette Fox
//
//  Created by Curin on 21/9/2025.
//  zamn, not my mac (2018) i got from ebay for $300 outing me
//

import UIKit
import AVFoundation


class LibraryViewController: UIViewController, UISearchResultsUpdating, UITableViewDelegate, UITextFieldDelegate, UITableViewDataSource, LibraryManagerDelegate, SettingsManagerDelegate, AVAudioPlayerDelegate {

    static var SUPPORTED_EXTENSIONS = ["mp3", "wav", "ogg"]

    var SONGS_CELL: String = "songCell"
    
    @IBOutlet weak var playPauseButton: UIButton!
    @IBOutlet weak var coverImageView: UIImageView!
    @IBOutlet weak var progressSlider: UISlider!
    @IBOutlet weak var libraryTableView: UITableView!
    @IBOutlet weak var titleTextContent: UITextField!
    @IBOutlet weak var composersLabel: UILabel!
    @IBOutlet weak var composersButton: UIButton!
    
    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var previousButton: UIButton!
    
    @IBOutlet weak var composerFilterButton: UIBarButtonItem!

    var playing: Bool = false

    var currentlyActiveSong: SongMeta?
    var loadedSongMetadata: [SongMeta] = []
    var filteredSongMetadata: [SongMeta] = []
    var filterTitle = ""
    var filterComposers: [String] = []
    
    var firstTimeRun = false

    var audioPlayer: AVAudioPlayer?
    var progressBarUpdateTimer: Timer = Timer()

    // json files
    let fileHandler: FileHandler = FileHandler()
    var metaFileHandler: FileHandler = FileHandler(subDirectory: Settings.metadataFolder)
    var settings: Settings = Settings()

    override func viewDidLoad() {
        super.viewDidLoad()

        libraryTableView.register(UITableViewCell.self, forCellReuseIdentifier: SONGS_CELL)
        libraryTableView.delegate = self
        libraryTableView.dataSource = self
        titleTextContent.delegate = self

        // handle loading/saving settings
        if let loadedSettings: Settings = fileHandler.readJsonFile(fileName: Settings.settingsFile) {
            settings = loadedSettings
        } else {
            print("Settings was not found, first time run!")
            firstTimeRun = true
        }
        updateSettingsFile()

        refreshPlaylist()
        
        // try to get the last playing song
        if loadedSongMetadata.count > 0 {
            for songMeta in loadedSongMetadata {
                if songMeta.displayName == settings.lastPlayingSongTitle {
                    currentlyActiveSong = songMeta
                    break
                }
            }

            // play the active song if so
            if currentlyActiveSong != nil {
                playSongFromMeta(currentlyActiveSong)
            }
        }
        pauseAudio()
        refreshPlayerUI()

        // try to set audio out mode to playback so it still plays when the ringer switch is off
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])

        // set up timer to update the progress bar automatically
        progressBarUpdateTimer = Timer.scheduledTimer(timeInterval: 0.016, target: self, selector: #selector(progressBarUpdate), userInfo: nil, repeats: true)


        // create search bar
        // based on superhero lab3 task
        let searchController = UISearchController(searchResultsController: nil)
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search Library"
        searchController.hidesNavigationBarDuringPresentation = false
        navigationItem.searchController = searchController
        // This view controller decides how the search controller is presented
        definesPresentationContext = true


        // show a welcome screen if this is a first-time user
        if firstTimeRun {
            //alert(title: "Welcome to CassetteFox!", message: "CassetteFox is a local music player. It is designed to make loading and playing music files as simple as possible, without having to inject them into the system-level music library via iTunes.")
            performSegue(withIdentifier: "welcomeScreenSegue", sender: nil)
        }
        
    }

    @IBAction func playPauseButtonPressed(_ sender: Any) {
        // toggle playing state
        if playing {
            pauseAudio()
        } else {
            resumeAudio()
        }

        refreshPlayerUI()
    }
    
    @IBAction func previousButtonPressed(_ sender: Any) {
        if let audioPlayer = audioPlayer {
            audioPlayer.currentTime = 0
            progressSlider.value = 0
        }
    }
    
    
    @IBAction func nextButtonPressed(_ sender: Any) {
        if let audioPlayer = audioPlayer {
            //audioPlayer.currentTime = audioPlayer.duration
            //progressSlider.value = 1

            audioPlayerFinished(audioPlayer)
        }
    }

    // load music files
    func refreshPlaylist() {
        let musicFolder = settings.libraryFolder

        print("Using library folder: \(musicFolder)")

        loadedSongMetadata.removeAll()
        filteredSongMetadata.removeAll()
        if fileHandler.ensureDirectoryExists(folderName: musicFolder) {
            if let musicFileURLs = fileHandler.readFilesInDirectory(folderName: musicFolder) {

                print("Found files in \(musicFolder):")                
                for fileURL in musicFileURLs {
                    let fileName = (fileURL.lastPathComponent as NSString).deletingPathExtension

                    // skip songs that aren't in the supported extensions list
                    if !LibraryViewController.SUPPORTED_EXTENSIONS.contains(fileURL.pathExtension) { continue }
                    print("- \(fileName)")

                    // get metadata for this song, creating or loading as appropriate
                    let songMeta = loadSongMetaFile(fileURL: fileURL, fileName: fileName)
                    loadedSongMetadata.append(songMeta)
                }

                print("Loaded \(loadedSongMetadata.count)/\(musicFileURLs.count) files")
            } else {
                print("No files found in \(musicFolder)")
            }
        }

        // sort songs alphabetically
        loadedSongMetadata.sort()

        // allow swapping playlists without stopping the current song
        //currentlyActiveSong = nil

        refreshPlayerUI()
        refreshLibraryUI()
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if !flag { return }

        print("Audio finished!")
        audioPlayerFinished(player)

    }

    func audioPlayerFinished(_ player: AVAudioPlayer)
    {
        // restart current song
        if settings.looping {
            print("Looping current song")
            playSongFromMeta(currentlyActiveSong)

        // go to the next song
        } else if settings.autoPlay, let currentSong = currentlyActiveSong {
            print("Next song. Random: \(settings.shuffle)")
            currentlyActiveSong = getNextSongMeta(currentSong, random: settings.shuffle)
            playSongFromMeta(currentlyActiveSong)

        // stop the song player completely
        } else {
            print("Stopping audio player")
            currentlyActiveSong = nil

            player.stop()
        }

        refreshPlayerUI()
    }

    func getNextSongMeta(_ currentSongMeta: SongMeta, random: Bool = false) -> SongMeta? {
        var nextSong: SongMeta?

        // random song url
        if random,
            let nextSongMeta = filteredSongMetadata.randomElement(),
            nextSongMeta != currentSongMeta {

            nextSong = nextSongMeta

        // find current song url and go to the next one
        } else if let currentSongIndex = filteredSongMetadata.firstIndex(of: currentSongMeta) {

            // next song
            if currentSongIndex < filteredSongMetadata.count - 1 {
                nextSong = filteredSongMetadata[currentSongIndex + 1]

            // cycle to song 0 if the current song is the last entry
            } else {
                if filteredSongMetadata.count > 0 {
                    nextSong = filteredSongMetadata[0]
                }

            }
        }

        if let nextSong = nextSong {
            print("Next song is \(nextSong.displayName)")
        } else {
            print("Next song not found.")
        }
        return nextSong
    }
    
    @IBAction func progressSliderMoved(_ sender: Any) {
        if let audioPlayer = audioPlayer {
            let normalisedTime = progressSlider.value

            audioPlayer.currentTime = Double(normalisedTime) * audioPlayer.duration
        }
    }
    
    @objc func progressBarUpdate() {
        if playing, let audioPlayer = audioPlayer {
            let normalisedTime = Float(audioPlayer.currentTime / audioPlayer.duration)

            progressSlider.value = normalisedTime


            
        }
    }

    // update the content of fields in the player ui
    func refreshPlayerUI() {
        let playImage = UIImage(systemName: "play.fill")
        let pauseImage = UIImage(systemName: "pause.fill")

        let nextImage = UIImage(systemName: "forward.end.fill")
        let previousImage = UIImage(systemName: "backward.end.fill")
        let replayImage = UIImage(systemName: "arrowshape.turn.up.backward.fill")
/*
        var defaultCoverImage = UIImage(systemName: "headphones")

        if let url = Bundle.main.url(forResource: "icon", withExtension: "png") {
            defaultCoverImage = UIImage(from: url)
        }
*/
        let defaultCoverImage = UIImage(named: "Icon")

        // disable player UI if there is no song selected for it to control
        let playerUIEnabled = currentlyActiveSong != nil
        titleTextContent.isEnabled = playerUIEnabled
        playPauseButton.isEnabled = playerUIEnabled
        progressSlider.isEnabled = playerUIEnabled
        composersButton.isEnabled = playerUIEnabled
        nextButton.isEnabled = playerUIEnabled
        previousButton.isEnabled = playerUIEnabled

        // reset cover image
        if !playerUIEnabled {
            coverImageView.image = defaultCoverImage
        }

        // current song details
        if let songMeta = currentlyActiveSong {
            titleTextContent.text = songMeta.displayName
            composersLabel.text = composerStringFrom(composers: songMeta.composers)
        }

        // get image from song metadata if it has one
        if let songMeta = currentlyActiveSong, let fileURL = songMeta.fileURL {
            let asset = AVURLAsset(url: fileURL)

            // make a thing that loads the metadata
            // learnt from apple documentation https://developer.apple.com/documentation/avfoundation/avasset
            Task {
                print("Reading song file's metadata...")
                for format in try await asset.load(.availableMetadataFormats) {
                    let metadata = try await asset.loadMetadata(for: format)
                    print("Got metadata for \(format)")

                    // find the first artwork in the file
                    guard let artworkItem = AVMetadataItem.metadataItems(from: metadata, filteredByIdentifier: .commonIdentifierArtwork).first else {
                        print("Cover artwork not found")
                        coverImageView.image = defaultCoverImage
                        return
                    }

                    // get the raw image data from the filtered data
                    guard let imageData = try await artworkItem.load(.dataValue) else {
                        print("Could not load image data")
                        coverImageView.image = defaultCoverImage
                        return
                    }

                    coverImageView.image = UIImage(data: imageData)
                    print("Cover image loaded!")
                }

            }

        }

        // play/pause button state
        if playing {
            playPauseButton.setImage(pauseImage, for: .normal)
        }
        else {
            playPauseButton.setImage(playImage, for: .normal)
        }

        // loop buttons state
        if settings.looping {
            nextButton.setImage(replayImage, for: .normal)
            previousButton.isEnabled = false
        } else {
            nextButton.setImage(nextImage, for: .normal)
            previousButton.setImage(previousImage, for: .normal)
        }

        // show placeholder text when there is no song for the player to control
        if !playerUIEnabled {
            titleTextContent.text = "No song selected"
            composersLabel.text = ""

            playPauseButton.setImage(playImage, for: .normal)
        }

    }

    // refresh the library table
    func refreshLibraryUI() {

        filteredSongMetadata = []

        // show all tracks if there are no filters
        if filterTitle == "" && filterComposers.count == 0 {
            print("no filters in place; showing all tracks")

            for song in loadedSongMetadata {
                filteredSongMetadata.append(song)
            }

        // handle filters
        } else {

            // match tracks
            print(filterTitle)
            print(filterComposers)
            for song in loadedSongMetadata {
                var matchedTitle = filterTitle == ""
                var matchedComposers = filterComposers.count == 0

                // filter by substring of display name
                if filterTitle != "", song.displayName.lowercased().contains(filterTitle.lowercased()) {
                    matchedTitle = true
                }

                // filter by tracks that have all selected composers
                if Set(filterComposers).isSubset(of: Set(song.composers)) {
                    matchedComposers = true
                }

                if matchedTitle && matchedComposers {
                    filteredSongMetadata.append(song)
                }
            }
        
        }

        // change composer filter icon to filled when it is actively filtering
        if filterComposers.count > 0 {
            composerFilterButton.image = UIImage(systemName: "tag.fill")
        } else {
            composerFilterButton.image = UIImage(systemName: "tag")
        }

        libraryTableView.reloadData()

    }

    // start playing a song from its meta file details
    func playSongFromMeta(_ songMeta: SongMeta?) {
        if let songMeta = songMeta, let fileURL = songMeta.fileURL {
            playAudio(fileURL: fileURL)

            settings.lastPlayingSongTitle = songMeta.displayName
            updateSettingsFile()
        }
    }

    // play audio from a URL via AVAudioPlayer
    func playAudio(fileURL: URL)
    {
        playing = false

        do {
            print("Playing audio from URL: \(fileURL)")

            audioPlayer = try AVAudioPlayer(contentsOf: fileURL)
            if let audioPlayer = audioPlayer {
                audioPlayer.delegate = self
                audioPlayer.prepareToPlay()
                audioPlayer.play()

                playing = true
            }

        } catch {
            print("Audio Player error: \(error)")

        }
    }

    func resumeAudio()
    {   
        if let audioPlayer = audioPlayer {
            print("Audio resumed")
            audioPlayer.play()
            playing = true
        }
    }

    func pauseAudio()
    {
        if let audioPlayer = audioPlayer {
            print("Audio paused")
            audioPlayer.pause()
            playing = false
        }
    }

    // read song meta files
    func loadSongMetaFile(fileURL: URL, fileName: String) -> SongMeta {
        let songMeta = SongMeta(fileURL: fileURL, displayName: "\(fileName)")

        if fileHandler.ensureDirectoryExists(folderName: Settings.metadataFolder) && metaFileHandler.isFileManagementEnabled {
            let metaFileName = metaFileNameFromURL(fileURL)

            if let loadedMeta: SongMeta = metaFileHandler.readJsonFile(fileName: metaFileName) {
                print("Found existing meta for \(fileName)")
                loadedMeta.fileURL = fileURL

                return loadedMeta
                
            } else {
                print("Meta does not exist, using new metadata for \(fileName)")

                // save the meta file
                metaFileHandler.writeJsonFile(item: songMeta, fileName: metaFileName)

            }

        } else {
            print("Meta folder not found. Using runtime metadata")

        }

        return songMeta
    }

    // write song meta files
    func updateSongMetaFile(songMeta: SongMeta) {
        if fileHandler.ensureDirectoryExists(folderName: Settings.metadataFolder) && metaFileHandler.isFileManagementEnabled {

            if let fileURL = songMeta.fileURL {
                metaFileHandler.writeJsonFile(item: songMeta, fileName: metaFileNameFromURL(fileURL))
            }

        } else {
            print("Meta folder not found. Changes will not be saved")

        }

    }

    func updateSettingsFile() {
        fileHandler.writeJsonFile(item: settings, fileName: Settings.settingsFile)

        refreshPlayerUI()
    }


    func changePlaylistFolder(_ playlistFolder: String) {
        settings.libraryFolder = playlistFolder

        refreshPlaylist()
        updateSettingsFile()
    }

    // generate a meta json file name from a url
    func metaFileNameFromURL(_ url: URL) -> String {
        let fileName = (url.lastPathComponent as NSString).deletingPathExtension
        return "\(fileName).json"
    }

    // compose a composer string containing song's composers or "No composers" if there are no composers
    func composerStringFrom(composers: [String]) -> String {
        if composers.count > 0 {
            return composers.joined(separator: ", ")
        } else {
            return ""
        }
    }

    // unused
    @IBAction func titleTextChanged(_ sender: Any) {
    }
    
    // update the meta of a song when the text in the title box is edited
    @IBAction func titleTextSubmitted(_ sender: Any) {
        if let titleText = titleTextContent.text {
            if let songMeta = currentlyActiveSong {

                // reset filename based on URL if empty
                if titleText == "" {
                    if let url = songMeta.fileURL {
                        songMeta.displayName = (url.lastPathComponent as NSString).deletingPathExtension
                    } else {
                        songMeta.displayName = "Untitled"
                    }

                    refreshPlayerUI()
                } else {
                    songMeta.displayName = titleText
                }
                updateSongMetaFile(songMeta: songMeta)

                settings.lastPlayingSongTitle = songMeta.displayName
                updateSettingsFile()

            }
        }

        refreshLibraryUI()
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()

        return true
    }

    func updateSearchResults(for searchController: UISearchController) {
        guard let searchText = searchController.searchBar.text?.lowercased() else {
            return
        }

        if searchText.count > 0 {
            filterTitle = searchText
        }
        else {
            filterTitle = ""
        }
        refreshLibraryUI()
    }

    //
    //
    //

    // there is one section in the library
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    // allocate space for the loaded songs only
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredSongMetadata.count
    }
    
    // fill table data
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: SONGS_CELL, for: indexPath)
        var content = cell.defaultContentConfiguration()
        let songMeta = filteredSongMetadata[indexPath.row]
        
        // fill cell details
        content.text = songMeta.displayName
        content.secondaryText = composerStringFrom(composers: songMeta.composers)
        cell.contentConfiguration = content
        
        return cell

    }
    
    // cell was pressed, do something
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let songMeta = filteredSongMetadata[indexPath.row]

        currentlyActiveSong = songMeta

        // start playing song
        playSongFromMeta(currentlyActiveSong)

        refreshPlayerUI()
    }

    /*
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "reuseIdentifier", for: indexPath)

        // Configure the cell...

        return cell
    }
    */

    /*
    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the specified item to be editable.
        return true
    }
    */

    /*
    // Override to support editing the table view.
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            // Delete the row from the data source
            tableView.deleteRows(at: [indexPath], with: .fade)
        } else if editingStyle == .insert {
            // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
        }    
    }
    */

    /*
    // Override to support rearranging the table view.
    override func tableView(_ tableView: UITableView, moveRowAt fromIndexPath: IndexPath, to: IndexPath) {

    }
    */

    /*
    // Override to support conditional rearranging of the table view.
    override func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the item to be re-orderable.
        return true
    }
    */

    func addComposerToSong(composer: String) -> [String]? {
        if var songMeta = currentlyActiveSong {
            if songMeta.composers.contains(composer) {
                return songMeta.composers
            }

            songMeta.composers.append(composer)
            updateSongMetaFile(songMeta: songMeta)

            refreshPlayerUI()
            refreshLibraryUI()

            return songMeta.composers
        }
        return nil
    }
    
    func removeComposerFromSong(composer: String) -> [String]? {
        if let songMeta = currentlyActiveSong {
            if !songMeta.composers.contains(composer) {
                return songMeta.composers
            }

            songMeta.composers.removeAll(where: {$0 == composer})
            updateSongMetaFile(songMeta: songMeta)

            refreshPlayerUI()
            refreshLibraryUI()

            return songMeta.composers
        }
        return nil
    }

    func addComposerToFilter(composer: String) -> [String]? {
        filterComposers.append(composer)
        refreshLibraryUI()
        return filterComposers
    }
    
    func removeComposerFromFilter(composer: String) -> [String]? {
        filterComposers.removeAll(where: {$0 == composer})
        refreshLibraryUI()
        return filterComposers
    }

    func getSelectedComposers() -> [String]? {
        if let songMeta = currentlyActiveSong {
            return songMeta.composers
        }
        return nil
    }

    func getAllComposers() -> [String] {
        var composers: [String] = []
        for songMeta: SongMeta in loadedSongMetadata {
            composers.append(contentsOf: songMeta.composers)
        }
        return composers
    }

    func removeAllOccurencesOf(composer: String) {
        for songMeta: SongMeta in loadedSongMetadata {
            songMeta.composers.removeAll(where: {$0 == composer})

            //todo: it should only save the ones that were actually affected by the removal
            updateSongMetaFile(songMeta: songMeta)
        }

        refreshPlayerUI()
        refreshLibraryUI()
    }

    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
        if segue.identifier == "composersSegue" {
            let destination = segue.destination as! ComposersTableViewController

            // allow the destination to manage us through the manager delegate
            destination.libraryManagerDelegate = self

        } else if segue.identifier == "composerFilterSegue" {
            let destination = segue.destination as! ComposersTableFilterViewController

            // allow the destination to manage us through the manager delegate
            destination.libraryManagerDelegate = self
            destination.selectedComposers = filterComposers

        } else if segue.identifier == "settingsSegue" {
            let destination = segue.destination as! SettingsViewController

            destination.libraryManagerDelegate = self
            destination.settingsManagerDelegate = self
            destination.settingsPassthrough = settings

        }
    }

}
