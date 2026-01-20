//
//  PlaylistSelectTableViewController.swift
//  Cassette Fox
//
//  Created by Curin on 6/11/2025.
//

import UIKit

class PlaylistSelectTableViewController: UITableViewController {

    let PLAYLIST_CELL: String = "playlistCell"

    var playlistFolders: [String] = []

    weak var settingsManagerDelegate: SettingsManagerDelegate?

    let fileHandler: FileHandler = FileHandler()

    override func viewDidLoad() {
        super.viewDidLoad()

        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false

        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        // self.navigationItem.rightBarButtonItem = self.editButtonItem

        playlistFolders = updateFolderList()
    }

    func updateFolderList() -> [String] {
        var folderList: [String] = []

        if let fileURLs = fileHandler.readFilesInDirectory(folderName: "") {
            
            for fileURL in fileURLs {
                if !fileHandler.isDirectory(url: fileURL) { continue }

                let fileName = fileURL.lastPathComponent

                // ignore certain folders
                if fileName == Settings.metadataFolder { continue }
                if fileName.starts(with: ".") { continue }

                print("- \(fileName)")

                // get metadata for this song, creating or loading as appropriate
                folderList.append(fileName)
            }

        } else {
            print("No directories found")
        }

        return folderList
    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        return playlistFolders.count
    }

    // fill table data
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: PLAYLIST_CELL, for: indexPath)
        var content = cell.defaultContentConfiguration()
        let folderName = playlistFolders[indexPath.row]

        // fill cell details
        content.text = folderName
        if let songs = fileHandler.readFilesInDirectory(folderName: folderName) {
            content.secondaryText = "\(songs.count) files"
        } else {
            content.secondaryText = "Empty folder"
        }
        cell.contentConfiguration = content
        
        return cell

    }

    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the specified item to be editable.
        return false
    }
    
    // cell was pressed, do something
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let folderName = playlistFolders[indexPath.row]

        if let settingsManager = settingsManagerDelegate {
            settingsManager.changePlaylistFolder(folderName)
        }

        self.dismiss(animated: true, completion: nil)
    }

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

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
