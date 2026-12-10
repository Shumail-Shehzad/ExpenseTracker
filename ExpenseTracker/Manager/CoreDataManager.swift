import UIKit
import CoreData

@MainActor
final class CoreDataManager {

    // MARK: - Singleton

    static let shared = CoreDataManager()

    // MARK: - Testing Context

    private let injectedContext: NSManagedObjectContext?

    private init() {
        self.injectedContext = nil
    }

    init(context: NSManagedObjectContext) {
        self.injectedContext = context
    }

    // MARK: - Managed Object Context

    private var context: NSManagedObjectContext {

        if let injectedContext = injectedContext {
            return injectedContext
        }

        let appDelegate = UIApplication.shared.delegate as! AppDelegate

        return appDelegate.persistentContainer.viewContext
    }

    // MARK: - Add Expense

    func addExpense(
        title: String,
        amount: Decimal,
        category: String,
        date: Date
    ) throws {

        let expense = Expense(context: context)

        expense.id = UUID()
        expense.title = title
        expense.amount = NSDecimalNumber(decimal: amount)
        expense.category = category
        expense.date = date

        try saveContext()
    }

    // MARK: - Fetch Expenses

    func fetchExpenses() throws -> [Expense] {

        let request: NSFetchRequest<Expense> = Expense.fetchRequest()

        request.sortDescriptors = [
            NSSortDescriptor(
                key: "date",
                ascending: false
            )
        ]

        return try context.fetch(request)
    }

    // MARK: - Update Expense

    func updateExpense(
        _ expense: Expense,
        title: String,
        amount: Decimal,
        category: String,
        date: Date
    ) throws {

        expense.title = title
        expense.amount = NSDecimalNumber(decimal: amount)
        expense.category = category
        expense.date = date

        try saveContext()
    }

    // MARK: - Delete Expense

    func deleteExpense(_ expense: Expense) throws {

        context.delete(expense)

        try saveContext()
    }

    // MARK: - Save Context

    private func saveContext() throws {

        guard context.hasChanges else {
            return
        }

        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
