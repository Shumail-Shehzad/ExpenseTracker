import XCTest
import UIKit
import CoreData

@testable import ExpenseTracker

final class ExpenseTrackerTests: XCTestCase {

    // MARK: - Create Temporary Database

    @MainActor
    private func makeTestManager() throws -> CoreDataManager {

        let appDelegate = try XCTUnwrap(
            UIApplication.shared.delegate as? AppDelegate
        )

        let model = appDelegate
            .persistentContainer
            .managedObjectModel

        let container = NSPersistentContainer(
            name: "ExpenseTracker",
            managedObjectModel: model
        )

        try container.persistentStoreCoordinator.addPersistentStore(
            ofType: NSInMemoryStoreType,
            configurationName: nil,
            at: nil,
            options: nil
        )

        return CoreDataManager(
            context: container.viewContext
        )
    }

    // MARK: - Total Expense Test

    func testExpenseTotal() {

        let expenses = [500, 300]

        let total = expenses.reduce(0, +)

        XCTAssertEqual(total, 800)
    }

    // MARK: - Empty Expenses Test

    func testEmptyExpenses() {

        let expenses: [Int] = []

        let total = expenses.reduce(0, +)

        XCTAssertEqual(total, 0)
    }

    // MARK: - Single Expense Test

    func testSingleExpense() {

        let expenses = [1500]

        let total = expenses.reduce(0, +)

        XCTAssertEqual(total, 1500)
    }

    // MARK: - Decimal Amount Test

    func testDecimalExpenses() {

        let expenses: [Decimal] = [10.50, 20.25]

        let total = expenses.reduce(0, +)

        XCTAssertEqual(total, Decimal(30.75))
    }

    // MARK: - Add Expense Core Data Test

    @MainActor
    func testAddExpense() throws {

        let manager = try makeTestManager()

        let date = Date()

        try manager.addExpense(
            title: "Test Food",
            amount: 500,
            category: "Food",
            date: date
        )

        let expenses = try manager.fetchExpenses()

        XCTAssertEqual(expenses.count, 1)

        let expense = try XCTUnwrap(expenses.first)

        XCTAssertEqual(expense.title, "Test Food")

        XCTAssertEqual(
            expense.amount?.decimalValue,
            Decimal(500)
        )

        XCTAssertEqual(expense.category, "Food")

        XCTAssertEqual(expense.date, date)

        XCTAssertNotNil(expense.id)
    }

    // MARK: - Update Expense Core Data Test

    @MainActor
    func testUpdateExpense() throws {

        let manager = try makeTestManager()

        let originalDate = Date()

        try manager.addExpense(
            title: "Test Food",
            amount: 500,
            category: "Food",
            date: originalDate
        )

        let originalExpenses = try manager.fetchExpenses()

        let expense = try XCTUnwrap(
            originalExpenses.first
        )

        let originalID = try XCTUnwrap(expense.id)

        let updatedDate = originalDate.addingTimeInterval(86400)

        try manager.updateExpense(
            expense,
            title: "Test Internet",
            amount: 1500,
            category: "Bills",
            date: updatedDate
        )

        let updatedExpenses = try manager.fetchExpenses()

        XCTAssertEqual(updatedExpenses.count, 1)

        let updatedExpense = try XCTUnwrap(
            updatedExpenses.first
        )

        XCTAssertEqual(
            updatedExpense.title,
            "Test Internet"
        )

        XCTAssertEqual(
            updatedExpense.amount?.decimalValue,
            Decimal(1500)
        )

        XCTAssertEqual(
            updatedExpense.category,
            "Bills"
        )

        XCTAssertEqual(
            updatedExpense.date,
            updatedDate
        )

        XCTAssertEqual(
            updatedExpense.id,
            originalID
        )
    }

    // MARK: - Delete Expense Core Data Test

    @MainActor
    func testDeleteExpense() throws {

        // Arrange

        let manager = try makeTestManager()

        try manager.addExpense(
            title: "Test Transport",
            amount: 300,
            category: "Transport",
            date: Date()
        )

        let originalExpenses = try manager.fetchExpenses()

        XCTAssertEqual(originalExpenses.count, 1)

        let expense = try XCTUnwrap(
            originalExpenses.first
        )

        // Act

        try manager.deleteExpense(expense)

        // Assert

        let remainingExpenses = try manager.fetchExpenses()

        XCTAssertEqual(remainingExpenses.count, 0)

        XCTAssertTrue(remainingExpenses.isEmpty)
    }

    // MARK: - Empty Core Data Database Test

    @MainActor
    func testEmptyDatabase() throws {

        // Arrange

        let manager = try makeTestManager()

        // Act

        let expenses = try manager.fetchExpenses()

        // Assert

        XCTAssertTrue(expenses.isEmpty)

        XCTAssertEqual(expenses.count, 0)
    }

    // MARK: - Expense Sorting Test

    @MainActor
    func testExpenseSorting() throws {

        // Arrange

        let manager = try makeTestManager()

        let newestDate = Date()

        let middleDate = newestDate.addingTimeInterval(-86400)

        let oldestDate = newestDate.addingTimeInterval(-172800)

        try manager.addExpense(
            title: "Food",
            amount: 500,
            category: "Food",
            date: oldestDate
        )

        try manager.addExpense(
            title: "Internet",
            amount: 1500,
            category: "Bills",
            date: newestDate
        )

        try manager.addExpense(
            title: "Transport",
            amount: 300,
            category: "Transport",
            date: middleDate
        )

        // Act

        let expenses = try manager.fetchExpenses()

        // Assert

        XCTAssertEqual(expenses.count, 3)

        let titles = expenses.map { $0.title ?? "" }

        XCTAssertEqual(
            titles,
            ["Internet", "Transport", "Food"]
        )
    }
}
