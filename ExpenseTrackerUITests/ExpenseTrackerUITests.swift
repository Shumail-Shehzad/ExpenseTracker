import XCTest

final class ExpenseTrackerUITests: XCTestCase {

    // MARK: - Setup

    override func setUpWithError() throws {

        continueAfterFailure = false
    }

    // MARK: - Application Launch Test

    @MainActor
    func testApplicationLaunch() throws {

        let app = XCUIApplication()

        app.launchArguments = ["-UITesting"]

        app.launch()

        XCTAssertEqual(
            app.state,
            .runningForeground,
            "ExpenseTracker should launch successfully."
        )
    }

    // MARK: - Empty Storage Test

    @MainActor
    func testEmptyStorageOnLaunch() throws {

        let app = XCUIApplication()

        app.launchArguments = ["-UITesting"]

        app.launch()

        let totalAmountLabel =
            app.staticTexts["totalAmountLabel"]

        XCTAssertTrue(
            totalAmountLabel.waitForExistence(timeout: 5),
            "Total amount label should exist."
        )

        XCTAssertEqual(
            totalAmountLabel.label,
            "Rs. 0.00",
            "Total expenses should be zero."
        )

        let expensesTable =
            app.tables["expensesTableView"]

        XCTAssertTrue(
            expensesTable.exists,
            "Expenses table should exist."
        )

        XCTAssertEqual(
            expensesTable.cells.count,
            0,
            "Expense list should be empty."
        )

        let emptyLabel =
            app.staticTexts["emptyExpensesLabel"]

        XCTAssertTrue(
            emptyLabel.waitForExistence(timeout: 5),
            "Empty expenses message should appear."
        )
    }
}
