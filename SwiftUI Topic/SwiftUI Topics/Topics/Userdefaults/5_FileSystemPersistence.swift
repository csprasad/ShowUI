//
//
//  5_FileSystemPersistence.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `18/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 5: File System Persistence
struct UDFileSystemVisual: View {
    @State private var selectedDemo = 0
    @State private var writeContent = "Hello, file system!"
    @State private var readContent  = ""
    @State private var fileList: [String] = []
    @State private var statusMessage = ""
    @State private var statusIsError = false

    let demos = ["Directories", "Read & write", "File operations"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("File system persistence", systemImage: "folder.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appPurple)

                tabBar(demos, $selectedDemo)

                switch selectedDemo {
                case 0: directoriesView
                case 1: readWriteView
                default: fileOperationsView
                }
            }
        }
        .onAppear { refreshFileList() }
    }

    // MARK: Directories
    var directoriesView: some View {
        VStack(spacing: 8) {
            ForEach([
                (dir: "Documents",    icon: "doc.fill",           color: Color.appPurple,
                 use: "User files meant to be seen and shared. Backed up to iCloud.",
                 code: ".documentDirectory"),
                (dir: "Library/App Support", icon: "internaldrive.fill", color: Color(hex: "#1D4ED8"),
                 use: "App data the user doesn't interact with directly. Backed up.",
                 code: ".applicationSupportDirectory"),
                (dir: "Library/Caches", icon: "tray.2.fill",      color: Color(hex: "#0F766E"),
                 use: "Rebuildable data — network caches, thumbnails. NOT backed up. May be purged by OS.",
                 code: ".cachesDirectory"),
                (dir: "tmp/",         icon: "clock.fill",         color: Color(hex: "#B45309"),
                 use: "Temporary files the OS can delete between launches. Not backed up.",
                 code: "FileManager.default.temporaryDirectory"),
            ], id: \.dir) { item in
                dirRow(item.dir, icon: item.icon, color: item.color, use: item.use, code: item.code)
            }

            codeBlock("""
// Get a directory URL
func documentsURL() -> URL {
    FileManager.default.urls(
        for: .documentDirectory,
        in: .userDomainMask
    ).first!
}

// Append a filename
let fileURL = documentsURL()
    .appendingPathComponent("notes.json")
""")
        }
    }

    // MARK: Read & write
    var readWriteView: some View {
        VStack(spacing: 8) {
            // Write
            VStack(alignment: .leading, spacing: 6) {
                Text("Write to Documents/demo.txt").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.appPurple)
                TextEditor(text: $writeContent)
                    .frame(height: 60).font(.system(size: 12))
                    .padding(6).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 8))

                HStack(spacing: 8) {
                    Button("Write file") { writeFile() }.udButton(.appPurple)
                    Button("Read back") { readFile() }.udButton(Color(hex: "#0F766E"))
                    Button("Delete")    { deleteFile() }.udButton(.animCoral)
                }

                if !readContent.isEmpty {
                    Text("Read: \"\(readContent)\"")
                        .font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#0F766E"))
                        .padding(6).background(Color(hex: "#E1F5EE")).clipShape(RoundedRectangle(cornerRadius: 6))
                }
                if !statusMessage.isEmpty {
                    Text(statusMessage)
                        .font(.system(size: 10)).foregroundStyle(statusIsError ? Color.animCoral : Color.formGreen)
                        .padding(6)
                        .background(statusIsError ? Color(hex: "#FCEBEB") : Color(hex: "#E1F5EE"))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
            }

            // Directory listing
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text("Documents/ contents").font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary)
                    Spacer()
                    Button("Refresh") { refreshFileList() }.font(.system(size: 10)).foregroundStyle(Color.appPurple)
                        .buttonStyle(PressableButtonStyle())
                }
                if fileList.isEmpty {
                    Text("(empty directory)").font(.system(size: 10)).foregroundStyle(Color(.systemGray4))
                } else {
                    ForEach(fileList, id: \.self) { fname in
                        HStack(spacing: 6) {
                            Image(systemName: "doc.fill").font(.system(size: 10)).foregroundStyle(Color.appPurple)
                            Text(fname).font(.system(size: 10, design: .monospaced)).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .padding(8).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    // MARK: File operations
    var fileOperationsView: some View {
        VStack(spacing: 8) {
            codeBlock("""
let fm = FileManager.default

// Check existence
let exists = fm.fileExists(atPath: url.path)

// Create directory
try fm.createDirectory(at: dirURL,
    withIntermediateDirectories: true)

// Copy
try fm.copyItem(at: sourceURL, to: destURL)

// Move / rename
try fm.moveItem(at: oldURL, to: newURL)

// Delete
try fm.removeItem(at: fileURL)

// List directory
let contents = try fm.contentsOfDirectory(
    at: dirURL,
    includingPropertiesForKeys: [.fileSizeKey, .creationDateKey],
    options: .skipsHiddenFiles
)

// Get file size
let attrs = try fm.attributesOfItem(atPath: url.path)
let size  = attrs[.size] as? Int
""")

            ForEach([
                ("Write Data",    "try data.write(to: url, options: .atomic)"),
                ("Write String",  "try str.write(to: url, atomically: true, encoding: .utf8)"),
                ("Write JSON",    "try JSONEncoder().encode(obj).write(to: url)"),
                ("Read Data",     "let data = try Data(contentsOf: url)"),
                ("Read String",   "let str = try String(contentsOf: url, encoding: .utf8)"),
            ], id: \.0) { op, code in
                HStack(spacing: 8) {
                    Text(op).font(.system(size: 9, weight: .semibold)).foregroundStyle(Color.appPurple).frame(width: 72)
                    Text(code).font(.system(size: 8, design: .monospaced)).foregroundStyle(.secondary)
                }
                .padding(6).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 6))
            }
        }
    }

    func docsURL() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }

    func writeFile() {
        let url = docsURL().appendingPathComponent("demo.txt")
        do {
            try writeContent.write(to: url, atomically: true, encoding: .utf8)
            statusIsError = false
            statusMessage = "✓ Written to Documents/demo.txt"
            refreshFileList()
        } catch {
            statusIsError = true; statusMessage = "✗ \(error.localizedDescription)"
        }
    }

    func readFile() {
        let url = docsURL().appendingPathComponent("demo.txt")
        do {
            readContent = try String(contentsOf: url, encoding: .utf8)
            statusIsError = false; statusMessage = "✓ Read successfully"
        } catch {
            statusIsError = true; statusMessage = "✗ \(error.localizedDescription)"
            readContent = ""
        }
    }

    func deleteFile() {
        let url = docsURL().appendingPathComponent("demo.txt")
        do {
            try FileManager.default.removeItem(at: url)
            readContent = ""; statusIsError = false; statusMessage = "✓ Deleted"
            refreshFileList()
        } catch {
            statusIsError = true; statusMessage = "✗ \(error.localizedDescription)"
        }
    }

    func refreshFileList() {
        let url = docsURL()
        fileList = (try? FileManager.default.contentsOfDirectory(atPath: url.path)) ?? []
    }

    func dirRow(_ title: String, icon: String, color: Color, use: String, code: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: icon).font(.system(size: 13)).foregroundStyle(color).frame(width: 18)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 11, weight: .semibold)).foregroundStyle(color)
                Text(use).font(.system(size: 10)).foregroundStyle(.secondary)
                Text(code).font(.system(size: 8, design: .monospaced)).foregroundStyle(color)
                    .padding(4).background(color.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 4))
            }
        }
        .padding(8).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 8))
    }

    func codeBlock(_ t: String) -> some View {
        Text(t).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appPurple)
            .padding(8).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct UDFileSystemExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "FileManager — file system persistence")
            Text("FileManager provides access to the app sandbox. Use Documents for user files that should survive reinstall. Use Caches for rebuildable data. Atomically write with .atomic option to prevent partial-write corruption.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: ".documentDirectory — survives reinstall (if user backs up), shown in Files app for document-based apps.", color: .appPurple)
                StepRow(number: 2, text: ".applicationSupportDirectory — app data, backed up. Not visible to user. Create subdirectory with bundle ID.", color: .appPurple)
                StepRow(number: 3, text: ".cachesDirectory — rebuildable data. OS can purge it. Never store user data here.", color: .appPurple)
                StepRow(number: 4, text: "data.write(to: url, options: .atomic) — atomic write: writes to temp, renames to destination. Prevents corruption.", color: .appPurple)
                StepRow(number: 5, text: "Always handle errors — file system operations throw. Use try/catch, never try!.", color: .appPurple)
            }

            CalloutBox(style: .info, title: "Use .atomic for file writes", contentBody: "data.write(to: url, options: .atomic) first writes to a temporary file then atomically renames it to the destination. If the app crashes mid-write, the original file is preserved. Never write directly without .atomic for anything that matters.")

            CodeBlock(code: """
// Safe write helper
func saveJSON<T: Encodable>(_ value: T, to filename: String) throws {
    let data = try JSONEncoder().encode(value)
    let url  = try fileURL(for: filename)
    try data.write(to: url, options: .atomic)  // atomic = safe
}

// Safe read helper
func loadJSON<T: Decodable>(from filename: String, as type: T.Type) -> T? {
    guard let url  = try? fileURL(for: filename),
          let data = try? Data(contentsOf: url)
    else { return nil }
    return try? JSONDecoder().decode(T.self, from: data)
}

// Build URL
func fileURL(for filename: String) throws -> URL {
    try FileManager.default
        .url(for: .documentDirectory,
             in: .userDomainMask,
             appropriateFor: nil,
             create: true)
        .appendingPathComponent(filename)
}
""")
        }
    }
}
