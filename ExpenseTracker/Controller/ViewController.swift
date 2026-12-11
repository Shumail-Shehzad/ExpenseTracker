import UIKit
import CoreData

class ViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet weak var totalExpensesView: UIView!
    @IBOutlet weak var totalAmountLabel: UILabel!
    @IBOutlet weak var monthlySummaryButton: UIButton!
    @IBOutlet weak var tableView: UITableView!

    // MARK: - Properties

    private var expenses: [Expense] = []

    private let amountFormatter: NumberFormatter = {

        let formatter = NumberFormatter()

        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        return formatter

    }()

    private let dateFormatter: DateFormatter = {

        let formatter = DateFormatter()

        formatter.dateFormat = "dd MMM yyyy"

        return formatter

    }()

    // MARK: - View Lifecycle

    override func viewDidLoad() {

        super.viewDidLoad()

        setupUI()
        setupTableView()
        setupAccessibilityIdentifiers()
    }

    override func viewWillAppear(_ animated: Bool) {

        super.viewWillAppear(animated)

        loadExpenses()
    }

    // MARK: - Accessibility Identifiers

    private func setupAccessibilityIdentifiers() {

        totalAmountLabel.accessibilityIdentifier =
            "totalAmountLabel"

        tableView.accessibilityIdentifier =
            "expensesTableView"

        monthlySummaryButton.accessibilityIdentifier =
            "monthlySummaryButton"
    }

    // MARK: - UI Setup

    private func setupUI() {

        title = "ExpenseTracker"

        view.backgroundColor = .systemGroupedBackground

        navigationController?.navigationBar.prefersLargeTitles = true

        totalExpensesView.backgroundColor = .systemBlue
        totalExpensesView.layer.cornerRadius = 16
        totalExpensesView.clipsToBounds = true

        totalAmountLabel.text = "Rs. 0.00"
        totalAmountLabel.textColor = .white

        totalAmountLabel.font = .systemFont(
            ofSize: 32,
            weight: .bold
        )

        totalAmountLabel.adjustsFontSizeToFitWidth = true
        totalAmountLabel.minimumScaleFactor = 0.5

        var configuration = UIButton.Configuration.filled()

        configuration.title = "Monthly Summary"

        configuration.image = UIImage(
            systemName: "calendar"
        )

        configuration.imagePadding = 8

        configuration.baseForegroundColor = .systemBlue

        configuration.baseBackgroundColor =
            .secondarySystemGroupedBackground

        configuration.cornerStyle = .large

        monthlySummaryButton.configuration = configuration

        tableView.backgroundColor =
            .secondarySystemGroupedBackground

        tableView.layer.cornerRadius = 12
        tableView.clipsToBounds = true

        tableView.tableFooterView = UIView()
    }

    // MARK: - Table View Setup

    private func setupTableView() {

        tableView.delegate = self
        tableView.dataSource = self

        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 80

        tableView.separatorInset = UIEdgeInsets(
            top: 0,
            left: 16,
            bottom: 0,
            right: 16
        )
    }

    // MARK: - Load Expenses

    private func loadExpenses() {

        do {

            expenses = try CoreDataManager.shared.fetchExpenses()

            updateTotalExpenses()
            updateEmptyState()

            tableView.reloadData()

        } catch {

            showAlert(
                title: "Loading Failed",
                message: "Unable to load saved expenses."
            )
        }
    }

    // MARK: - Calculate Total Expenses

    private func updateTotalExpenses() {

        let total = expenses.reduce(
            Decimal.zero
        ) { result, expense in

            result + (
                expense.amount?.decimalValue ?? Decimal.zero
            )
        }

        totalAmountLabel.text = formatAmount(total)
    }

    // MARK: - Format Amount

    private func formatAmount(
        _ amount: Decimal
    ) -> String {

        let number = NSDecimalNumber(decimal: amount)

        let formattedAmount =
            amountFormatter.string(from: number)
            ?? number.stringValue

        return "Rs. \(formattedAmount)"
    }

    // MARK: - Empty State

    private func updateEmptyState() {

        if expenses.isEmpty {

            let emptyLabel = UILabel()

            emptyLabel.text = """
            No expenses yet.

            Tap + to add your first expense.
            """

            emptyLabel.accessibilityIdentifier =
                "emptyExpensesLabel"

            emptyLabel.isAccessibilityElement = true

            emptyLabel.textAlignment = .center
            emptyLabel.textColor = .secondaryLabel

            emptyLabel.font = .systemFont(
                ofSize: 15
            )

            emptyLabel.numberOfLines = 0

            tableView.backgroundView = emptyLabel
            tableView.separatorStyle = .none

        } else {

            tableView.backgroundView = nil
            tableView.separatorStyle = .singleLine
        }
    }

    // MARK: - Add Expense

    @IBAction func addExpenseTapped(
        _ sender: UIBarButtonItem
    ) {

        openExpenseForm()
    }

    // MARK: - Open Add or Edit Expense

    private func openExpenseForm(
        expense: Expense? = nil
    ) {

        guard let addExpenseVC =
            storyboard?.instantiateViewController(
                withIdentifier: "AddExpenseViewController"
            ) as? AddExpenseViewController else {

            showAlert(
                title: "Error",
                message: "Unable to open the expense form."
            )

            return
        }

        addExpenseVC.expenseToEdit = expense

        navigationController?.pushViewController(
            addExpenseVC,
            animated: true
        )
    }

    // MARK: - Open Monthly Summary

    @IBAction func monthlySummaryTapped(
        _ sender: UIButton
    ) {

        guard let monthlySummaryVC =
            storyboard?.instantiateViewController(
                withIdentifier: "MonthlySummaryViewController"
            ) as? MonthlySummaryViewController else {

            showAlert(
                title: "Error",
                message: "Unable to open Monthly Summary."
            )

            return
        }

        navigationController?.pushViewController(
            monthlySummaryVC,
            animated: true
        )
    }

    // MARK: - Delete Expense Confirmation

    private func confirmDeleteExpense(
        _ expense: Expense
    ) {

        let expenseTitle =
            expense.title ?? "this expense"

        let alert = UIAlertController(
            title: "Delete Expense",
            message: "Are you sure you want to delete \"\(expenseTitle)\"? This action cannot be undone.",
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(
                title: "Cancel",
                style: .cancel
            )
        )

        alert.addAction(
            UIAlertAction(
                title: "Delete",
                style: .destructive
            ) { [weak self] _ in

                self?.deleteExpense(expense)
            }
        )

        present(alert, animated: true)
    }

    // MARK: - Delete Expense

    private func deleteExpense(
        _ expense: Expense
    ) {

        do {

            try CoreDataManager.shared.deleteExpense(
                expense
            )

            loadExpenses()

        } catch {

            showAlert(
                title: "Delete Failed",
                message: "Unable to delete the expense. Please try again."
            )
        }
    }

    // MARK: - Show Alert

    private func showAlert(
        title: String,
        message: String
    ) {

        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(
                title: "OK",
                style: .default
            )
        )

        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource

extension ViewController: UITableViewDataSource {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        return expenses.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let identifier = "ExpenseCell"

        let cell = tableView.dequeueReusableCell(
            withIdentifier: identifier
        ) ?? UITableViewCell(
            style: .default,
            reuseIdentifier: identifier
        )

        let expense = expenses[indexPath.row]

        let expenseTitle =
            expense.title ?? "Unknown Expense"

        let category =
            expense.category ?? "Other"

        let amount =
            expense.amount?.decimalValue ?? Decimal.zero

        let date = expense.date.map {

            dateFormatter.string(from: $0)

        } ?? "Unknown Date"

        var content =
            UIListContentConfiguration.subtitleCell()

        content.text = expenseTitle

        content.textProperties.font = .systemFont(
            ofSize: 17,
            weight: .semibold
        )

        content.secondaryText = """
        \(formatAmount(amount))
        \(category) • \(date)
        """

        content.secondaryTextProperties.color =
            .secondaryLabel

        content.secondaryTextProperties.numberOfLines = 0

        content.image = UIImage(
            systemName: categoryIcon(for: category)
        )

        content.imageProperties.tintColor = .systemBlue

        content.imageProperties.maximumSize = CGSize(
            width: 28,
            height: 28
        )

        cell.contentConfiguration = content

        cell.backgroundColor =
            .secondarySystemGroupedBackground

        cell.selectionStyle = .default

        cell.accessoryType = .disclosureIndicator

        return cell
    }

    // MARK: - Category Icons

    private func categoryIcon(
        for category: String
    ) -> String {

        switch category {

        case "Food":
            return "fork.knife"

        case "Transport":
            return "car.fill"

        case "Shopping":
            return "cart.fill"

        case "Bills":
            return "doc.text.fill"

        case "Health":
            return "cross.case.fill"

        case "Entertainment":
            return "gamecontroller.fill"

        default:
            return "wallet.bifold.fill"
        }
    }
}

// MARK: - UITableViewDelegate

extension ViewController: UITableViewDelegate {

    // MARK: - Edit Expense

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        tableView.deselectRow(
            at: indexPath,
            animated: true
        )

        let selectedExpense = expenses[indexPath.row]

        openExpenseForm(
            expense: selectedExpense
        )
    }

    // MARK: - Swipe to Delete

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {

        let expense = expenses[indexPath.row]

        let deleteAction = UIContextualAction(
            style: .destructive,
            title: "Delete"
        ) { [weak self] _, _, completion in

            completion(false)

            self?.confirmDeleteExpense(expense)
        }

        deleteAction.image = UIImage(
            systemName: "trash"
        )

        deleteAction.backgroundColor = .systemRed

        let configuration = UISwipeActionsConfiguration(
            actions: [deleteAction]
        )

        configuration.performsFirstActionWithFullSwipe = false

        return configuration
    }
}
