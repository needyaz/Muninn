import Testing
import Foundation

@Suite struct BlindRetiredTestsGoneTests {
    private static let testsDir = URL(fileURLWithPath: #filePath).deletingLastPathComponent()

    @Test func retiredOpenSourceTidyFileIsDeleted() {
        let path = Self.testsDir.appendingPathComponent("BlindOpenSourceTidyTests.swift").path
        #expect(!FileManager.default.fileExists(atPath: path),
                "expected MuninnTests/BlindOpenSourceTidyTests.swift to be deleted, but it still exists")
    }
}
