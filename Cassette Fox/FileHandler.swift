//
//  FileHandler.swift
//  Cassette Fox
//
//  Created by Curin on 18/10/2025.
//

import Foundation

class FileHandler {

    var dataDirectory: URL // location where data will be read from

    var isFileManagementEnabled: Bool

    init() {

        // work out the file path
        do {
            dataDirectory = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            isFileManagementEnabled = true

        } catch {
            print("Could not get file path, file management will be disabled.")
            //Common.alert(title: "Failed to obtain file path", message: "No files will be read and this segment of the app will not function as expected!")

            dataDirectory = URL(fileURLWithPath: "")
            isFileManagementEnabled = false
            
        }

    }

    init(subDirectory: String) {

        // work out the file path
        do {
            dataDirectory = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true).appendingPathComponent(subDirectory)
            isFileManagementEnabled = true

        } catch {
            print("Could not get file path, file management will be disabled.")
            //Common.alert(title: "Failed to obtain file path", message: "No files will be read and this segment of the app will not function as expected!")

            dataDirectory = URL(fileURLWithPath: "")
            isFileManagementEnabled = false
            
        }
    }

    // reference: https://xavier7t.com/work-with-json-files-in-the-ios-document-directory
    func readJsonFile<T: Codable>(fileName: String) -> T? {
        if !isFileManagementEnabled { return nil }

        let file: URL = dataDirectory.appendingPathComponent(fileName)
        var data: Data?

        do {
            data = try Data(contentsOf: file)

        } catch {
            print("Did not contain valid or readable data: \(fileName)")

        }

        guard data != nil else {
            print("Did not contain any data: \(fileName)")
            return nil
        }

        // convert the data to type `T`
        do {
            print("Reading file: \(fileName)") // file.description

            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data!)

        } catch {
            print("\(fileName) could not be deserialised as type: \(T.self)\n\(error)")
            return nil

        }

    }

    func writeJsonFile<T: Codable>(item: T, fileName: String) {
        if !isFileManagementEnabled { return }

        let file: URL = dataDirectory.appendingPathComponent(fileName)

        // encode item to json
        do {
            print("Writing file: \(fileName)") // file.description

            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            try encoder.encode(item).write(to: file)

        } catch {
            fatalError("\(fileName) could not be written to\n\(error)")

        }

    }

    func readFilesInDirectory(folderName: String) -> [URL]? {
        if !isFileManagementEnabled { return nil }

        do {
            let folder: URL = dataDirectory.appendingPathComponent(folderName)

            let content = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil, options: [])

            return content

        } catch {
            fatalError("Could not read content of directory \(folderName)\n\(error)")

        }

    }

    func ensureDirectoryExists(folderName: String) -> Bool {
        if !isFileManagementEnabled { return false }

        do {
            let folder: URL = dataDirectory.appendingPathComponent(folderName)

            // relativePath turns the URL into a string
            try FileManager.default.createDirectory(atPath: folder.relativePath, withIntermediateDirectories: true)

            return true

        } catch {
            print("Could not create directory \(folderName)\n\(error)")

            return false
        }

    }

    func isDirectory(url: URL) -> Bool {
        var isDir: ObjCBool = false

        if isFileManagementEnabled && FileManager.default.fileExists(atPath: url.relativePath, isDirectory: &isDir)
        {
            return isDir.boolValue
        }

        return false


    }

}
