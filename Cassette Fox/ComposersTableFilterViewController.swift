//
//  ComposersTableFilterViewController.swift
//  Cassette Fox
//
//  Created by Curin on 08/11/2025.
//

import UIKit

class ComposersTableFilterViewController: UITableViewController {
 
    // table
    let CELL_COMPOSER = "composerCell"
    let SECTION_COMPOSER = 0

    var allComposers: Composers = Composers()
    var selectedComposers: [String] = []

    weak var libraryManagerDelegate: LibraryManagerDelegate?

    override func viewDidLoad() {
        super.viewDidLoad()

        // get all composers via the delegate
        if let libraryManager = libraryManagerDelegate {
            // all
            allComposers.names.append(contentsOf: libraryManager.getAllComposers())
        }

        // remove duplicates the simple bad way
        allComposers.names = Array(Set(allComposers.names))

        // sort the composers alphabetically
        allComposers.names.sort()

        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false

        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        //self.navigationItem.rightBarButtonItem = self.editButtonItem

    }

    // do things when the done button is pressed
    @IBAction func doneButtonPressed(_ sender: UIButton) {

        self.dismiss(animated: true, completion: nil)

    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return allComposers.names.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CELL_COMPOSER, for: indexPath)
        
        var content = cell.defaultContentConfiguration()
        let composer = allComposers.names[indexPath.row]
        let active = selectedComposers.contains(composer)
        
        content.text = composer
        content.secondaryText = if active { "Applied" } else { "" }
        cell.contentConfiguration = content

        /*
        if (active) {
            cell.contentView.backgroundColor = UIColor.tintColor
        } else {
            cell.contentView.backgroundColor = UIColor.systemBackground
        }*/
        
        return cell
    }
    /*
    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    */

    /*/ Override to support editing the table view.
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if indexPath.section != SECTION_COMPOSER {
            return
        }
        
        if editingStyle == .delete {

        } else if editingStyle == .insert {
            // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view

            //todo: add new composers with text entry
        }
    }
    */

    // do things when the cells are tapped
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section != SECTION_COMPOSER {
            return
        }

        let composer = allComposers.names[indexPath.row]

        if let libraryManager = libraryManagerDelegate {

            // remove composer if it is already there
            if selectedComposers.contains(composer) {
                if let composers = libraryManager.removeComposerFromFilter(composer: composer) {
                    selectedComposers = composers
                }

            // add composer if it is not there
            } else {
                if let composers = libraryManager.addComposerToFilter(composer: composer) {
                    selectedComposers = composers
                }

            }
        }

        tableView.reloadData()
    }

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



    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.

    }

}
