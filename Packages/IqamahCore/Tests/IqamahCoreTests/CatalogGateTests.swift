#if os(macOS)
import Foundation
import Testing

/// Task 14 (spec §6.4): runs `scripts/check_catalogs.py` in source-only mode (no `--lang`)
/// against the six **real** production catalogs: en placeholder sanity, translator comments,
/// en values present, en plural categories and mirror drift between duplicate keys.
/// The per-language gates and their fixtures are covered by `scripts/tests`.
/// Skipped when no `python3` is installed. macOS only (`Process`).
@Suite("Catalog gates")
struct CatalogGateTests {
    /// Repo root: …/Packages/IqamahCore/Tests/IqamahCoreTests/CatalogGateTests.swift → up 5.
    private static let repoRoot = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()

    static let python3: URL? = {
        // PATH and Homebrew/local installs first; /usr/bin/python3 last, because without the
        // Command Line Tools it is a stub that opens an install dialog.
        let fromPath = (ProcessInfo.processInfo.environment["PATH"] ?? "").split(separator: ":")
            .filter { $0 != "/usr/bin" }.map { "\($0)/python3" }
        let candidates = fromPath + ["/opt/homebrew/bin/python3", "/usr/local/bin/python3", "/usr/bin/python3"]
        for path in candidates where FileManager.default.isExecutableFile(atPath: path) {
            // Probe each candidate (a version check) before using it.
            let probe = Process()
            probe.executableURL = URL(fileURLWithPath: path)
            probe.arguments = ["-c", "import sys; sys.exit(0 if sys.version_info >= (3, 8) else 1)"]
            probe.standardOutput = FileHandle.nullDevice
            probe.standardError = FileHandle.nullDevice
            guard (try? probe.run()) != nil else { continue }
            probe.waitUntilExit()
            if probe.terminationStatus == 0 { return URL(fileURLWithPath: path) }
        }
        return nil
    }()

    @Test("check_catalogs.py passes the source gates on the real catalogs",
          .enabled(if: CatalogGateTests.python3 != nil, "python3 not available"))
    func realCatalogsPassSourceGates() throws {
        let python = try #require(Self.python3)
        let script = Self.repoRoot.appendingPathComponent("scripts/check_catalogs.py")
        #expect(FileManager.default.fileExists(atPath: script.path), "missing \(script.path)")

        let process = Process()
        process.executableURL = python
        process.arguments = [script.path, "--root", Self.repoRoot.path]
        process.currentDirectoryURL = Self.repoRoot
        let output = Pipe()
        process.standardOutput = output
        process.standardError = output
        try process.run()
        let data = output.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        let text = String(decoding: data, as: UTF8.self)
        #expect(process.terminationStatus == 0, "check_catalogs.py failed:\n\(text)")
        #expect(text.isEmpty, "unexpected output:\n\(text)")
    }
}
#endif
