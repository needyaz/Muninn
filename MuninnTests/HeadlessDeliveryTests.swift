import Testing
import Foundation

/// Guards the Picard onboarding: unit tests run headless via `xcrun xctest`, and `deliver-macos` archives unsigned.
@Suite struct HeadlessDeliveryTests {
    private static let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()

    private static func read(_ name: String) throws -> String {
        try String(contentsOf: root.appendingPathComponent(name), encoding: .utf8)
    }

    private static func make(_ args: [String]) throws -> String {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/make")
        p.arguments = ["-n", "-C", root.path] + args
        let pipe = Pipe()
        p.standardOutput = pipe
        try p.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        return String(decoding: data, as: UTF8.self)
    }

    @Test func unitTestBundleIsNotAppHosted() throws {
        let yml = try Self.read("project.yml")
        #expect(!yml.contains("TEST_HOST"))
        #expect(!yml.contains("BUNDLE_LOADER"))
        #expect(yml.contains("MuninnApp.swift"))
    }

    @Test func testAppleRunsXctestDirectly() throws {
        let out = try Self.make(["test-apple"])
        #expect(out.contains("build-for-testing"))
        #expect(out.contains("xcrun xctest"))
        #expect(out.contains("MuninnTests.xctest"))
    }

    @Test func deliverMacosArchivesUnsigned() throws {
        let out = try Self.make(["deliver-macos", "OUT=/tmp/muninn-out", "BUILD_NUMBER=77"])
        #expect(out.contains("/tmp/muninn-out/app.xcarchive"))
        #expect(out.contains("CURRENT_PROJECT_VERSION=77"))
        #expect(out.contains("MUNINN_BUNDLE_ID=blue.luci.Muninn"))
        #expect(out.contains("CODE_SIGNING_ALLOWED=NO"))
        #expect(out.contains("DEVELOPMENT_TEAM= "))
        #expect(out.contains(" archive"))
    }
}
