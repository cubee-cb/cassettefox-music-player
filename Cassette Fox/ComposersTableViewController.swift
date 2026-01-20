//
//  ComposersTableViewController.swift
//  Cassette Fox
//
//  Created by Curin on 22/10/2025.
//

import UIKit

class ComposersTableViewController: UITableViewController, UITextFieldDelegate {
 
    // table
    let CELL_COMPOSER = "composerCell"

    let SECTION_COMPOSER = 0

    var allComposers: Composers = Composers()
    var selectedComposers: [String] = []

    weak var libraryManagerDelegate: LibraryManagerDelegate?

    @IBOutlet weak var composerTextField: UITextField!
    
    // json files
    let fileHandler: FileHandler = FileHandler()

    override func viewDidLoad() {
        super.viewDidLoad()

        // handle loading/saving composers
        if let loadedComposers: Composers = fileHandler.readJsonFile(fileName: Settings.composersFile) {
            allComposers = loadedComposers
        }

        // get composers via the delegate
        if let libraryManager = libraryManagerDelegate {
            // selected
            if let composers = libraryManager.getSelectedComposers() {
                selectedComposers = composers
            }

            // all
            allComposers.names.append(contentsOf: libraryManager.getAllComposers())

        }

        // remove duplicates the simple bad way
        allComposers.names = Array(Set(allComposers.names))

        // sort the composers alphabetically
        allComposers.names.sort()

        // make it permanent
        fileHandler.writeJsonFile(item: allComposers, fileName: Settings.composersFile)

        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false

        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        //self.navigationItem.rightBarButtonItem = self.editButtonItem

        composerTextField.delegate = self
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        addComposerFromTextField(textField)

        return true
    }

    // do things when the done button is pressed
    @IBAction func composerEntryButtonPressed(_ sender: UIButton) {
        
        addComposerFromTextField(composerTextField)

        self.dismiss(animated: true, completion: nil)

    }

    func addComposerFromTextField(_ textField: UITextField) {
        guard let composer = textField.text else { return }

        if composer == "" {
            print("Empty string")
            return
        }

        if !allComposers.names.contains(composer) {
            allComposers.names.append(composer)
            print("Added new composer: \(composer)")
        }
        tableView.reloadData()

        // add the new composer to the current song
        if let libraryManager = libraryManagerDelegate {

            if !selectedComposers.contains(composer) {
                if let composers = libraryManager.addComposerToSong(composer: composer) {
                    selectedComposers = composers
                    print(selectedComposers)
                }

            }
        }

        // remove duplicates the simple bad way
        allComposers.names = Array(Set(allComposers.names))

        // sort the composers alphabetically
        allComposers.names.sort()

        // make it permanent
        fileHandler.writeJsonFile(item: allComposers, fileName: Settings.composersFile)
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

    // Override to support editing the table view.
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if indexPath.section != SECTION_COMPOSER {
            return
        }
        
        if editingStyle == .delete {

            let removedComposer = allComposers.names[indexPath.row]

            // remove the composer from all songs that have it
            if let libraryManager = libraryManagerDelegate {
                libraryManager.removeAllOccurencesOf(composer: removedComposer)
            }
            
            if let index = selectedComposers.firstIndex(of: removedComposer) {
                selectedComposers.remove(at: index)
            }

            allComposers.names.remove(at: indexPath.row)

            // delete the row from the data source, etc
            tableView.performBatchUpdates({
                self.tableView.deleteRows(at: [indexPath], with: .fade)
            }, completion: nil) 

            // make it permanent
            fileHandler.writeJsonFile(item: allComposers, fileName: Settings.composersFile)

        } else if editingStyle == .insert {
            // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view

            //todo: add new composers with text entry
        }
    }

    // do things when the cells are tapped
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section != SECTION_COMPOSER {
            return
        }

        let composer = allComposers.names[indexPath.row]

        if let libraryManager = libraryManagerDelegate {

            // remove composer if it is already there
            if selectedComposers.contains(composer) {
                if let composers = libraryManager.removeComposerFromSong(composer: composer) {
                    selectedComposers = composers
                }

            // add composer if it is not there
            } else {
                if let composers = libraryManager.addComposerToSong(composer: composer) {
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
