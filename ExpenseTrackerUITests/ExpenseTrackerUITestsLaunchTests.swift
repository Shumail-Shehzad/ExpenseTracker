//
//  ExpenseTrackerUITestsLaunchTests.swift
//  ExpenseTrackerUITests
//
//  Created by Sanwal on 10/12/2026.
//

import XCTest

final class ExpenseTrackerUITestsLaunchTests: XCTestCase {

    override class var runsForEachTargetApplicationUIConfiguration: Bool {

        true
    }

    // MARK: - Setup

    override func setUpWithError() throws {

        continueAfterFailure = false
    }

    // MARK: - Launch Screenshot Test

    @MainActor
    func testLaunch() throws {

        let app = XCUIApplication()

        app.launchArguments = ["-UITesting"]

        app.launch()

        XCTAssertEqual(
            app.state,
            .runningForeground,
            "ExpenseTracker should launch successfully."
        )

        let attachment = XCTAttachment(
            screenshot: app.screenshot()
        )

        attachment.name = "Launch Screen"

        attachment.lifetime = .keepAlways

        add(attachment)
    }
}
