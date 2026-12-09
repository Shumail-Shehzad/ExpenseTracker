
import UIKit
import CoreData

class MonthlySummaryViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet weak var monthLabel: UILabel!
    @IBOutlet weak var previousMonthButton: UIButton!
    @IBOutlet weak var nextMonthButton: UIButton!
    @IBOutlet weak var summaryCardView: UIView!
    @IBOutlet weak var totalAmountLabel: UILabel!
    @IBOutlet weak var expenseCountLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!

    // MARK: - Properties

    private var selectedMonth = Date()

    private var monthlyExpenses: [Expense] = []

    private var categoryTotals: [
        (category: String, amount: Decimal)
    ] = []

    private let calendar = Calendar.current

    private let monthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()

    private let amountFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    // MARK: - View Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        setupTableView()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        loadMonthlyExpenses()
    }

    // MARK: - UI Setup

    private func setupUI() {

        title = "Monthly Summary"

        view.backgroundColor = .systemGroupedBackground

        navigationItem.largeTitleDisplayMode = .never

        monthLabel.font = .systemFont(
            ofSize: 20,
            weight: .semibold
        )

        monthLabel.textAlignment = .center
        monthLabel.textColor = .label

        monthLabel.adjustsFontSizeToFitWidth = true
        monthLabel.minimumScaleFactor = 0.7

        previousMonthButton.setImage(
            UIImage(systemName: "chevron.left"),
            for: .normal
        )

        nextMonthButton.setImage(
            UIImage(systemName: "chevron.right"),
            for: .normal
        )

        previousMonthButton.tintColor = .systemBlue
        nextMonthButton.tintColor = .systemBlue

        summaryCardView.backgroundColor = .systemBlue
        summaryCardView.layer.cornerRadius = 16
        summaryCardView.clipsToBounds = true

        totalAmountLabel.textColor = .white

        totalAmountLabel.font = .systemFont(
            ofSize: 32,
            weight: .bold
        )

        totalAmountLabel.adjustsFontSizeToFitWidth = true
        totalAmountLabel.minimumScaleFactor = 0.5

        expenseCountLabel.textColor = .white

        expenseCountLabel.font = .systemFont(
            ofSize: 14,
            weight: .regular
        )

        updateMonthLabel()
    }

    // MARK: - Table View Setup

    private func setupTableView() {

        tableView.delegate = self
        tableView.dataSource = self

        tableView.backgroundColor =
            .secondarySystemGroupedBackground

        tableView.layer.cornerRadius = 12
        tableView.clipsToBounds = true

        tableView.rowHeight = 60

        tableView.allowsSelection = false

        tableView.tableFooterView = UIView()

        tableView.separatorInset = UIEdgeInsets(
            top: 0,
            left: 16,
            bottom: 0,
            right: 16
        )

        setupTableHeader()
    }

    // MARK: - Table Header

    private func setupTableHeader() {

        let headerView = UIView(
            frame: CGRect(
                x: 0,
                y: 0,
                width: tableView.bounds.width,
                height: 50
            )
        )

        headerView.backgroundColor =
            .secondarySystemGroupedBackground

        let headingLabel = UILabel()

        headingLabel.translatesAutoresizingMaskIntoConstraints = false

        headingLabel.text = "Category Breakdown"

        headingLabel.font = .systemFont(
            ofSize: 20,
            weight: .bold
        )

        headingLabel.textColor = .label

        headerView.addSubview(headingLabel)

        NSLayoutConstraint.activate([

            headingLabel.leadingAnchor.constraint(
                equalTo: headerView.leadingAnchor,
                constant: 16
            ),

            headingLabel.trailingAnchor.constraint(
                equalTo: headerView.trailingAnchor,
                constant: -16
            ),

            headingLabel.centerYAnchor.constraint(
                equalTo: headerView.centerYAnchor
            )
        ])

        tableView.tableHeaderView = headerView
    }

    // MARK: - Load Monthly Expenses

    private func loadMonthlyExpenses() {

        updateMonthLabel()

        do {

            let allExpenses =
                try CoreDataManager.shared.fetchExpenses()

            monthlyExpenses = allExpenses.filter { expense in

                guard let expenseDate = expense.date else {
                    return false
                }

                return calendar.isDate(
                    expenseDate,
                    equalTo: selectedMonth,
                    toGranularity: .month
                )
            }

            calculateCategoryTotals()
            updateSummaryCard()
            updateEmptyState()

            tableView.reloadData()

        } catch {

            monthlyExpenses.removeAll()
            categoryTotals.removeAll()

            totalAmountLabel.text = "Unavailable"
            expenseCountLabel.text = "Unable to load expenses"

            tableView.backgroundView = nil
            tableView.reloadData()

            showAlert(
                title: "Loading Failed",
                message: "Unable to load monthly expenses."
            )
        }
    }

    // MARK: - Update Month Label

    private func updateMonthLabel() {

        monthLabel.text =
            monthFormatter.string(from: selectedMonth)
    }

    // MARK: - Calculate Monthly Total

    private func updateSummaryCard() {

        let total = monthlyExpenses.reduce(
            Decimal.zero
        ) { result, expense in

            result + (
                expense.amount?.decimalValue ?? Decimal.zero
            )
        }

        totalAmountLabel.text = formatAmount(total)

        let count = monthlyExpenses.count

        expenseCountLabel.text = count == 1
            ? "1 recorded expense"
            : "\(count) recorded expenses"
    }

    // MARK: - Calculate Category Totals

    private func calculateCategoryTotals() {

        var totals: [String: Decimal] = [:]

        for expense in monthlyExpenses {

            let category = expense.category ?? "Other"

            let amount =
                expense.amount?.decimalValue ?? Decimal.zero

            totals[category, default: Decimal.zero] += amount
        }

        categoryTotals = totals.map {

            (
                category: $0.key,
                amount: $0.value
            )

        }.sorted {

            if $0.amount == $1.amount {
                return $0.category < $1.category
            }

            return $0.amount > $1.amount
        }
    }

    // MARK: - Format Amount

    private func formatAmount(_ amount: Decimal) -> String {

        let number = NSDecimalNumber(decimal: amount)

        let formattedAmount =
            amountFormatter.string(from: number)
            ?? number.stringValue

        return "Rs. \(formattedAmount)"
    }

    // MARK: - Empty State

    private func updateEmptyState() {

        if categoryTotals.isEmpty {

            let emptyLabel = UILabel()

            emptyLabel.text = """
            No expenses recorded
            for this month.
            """

            emptyLabel.textAlignment = .center
            emptyLabel.textColor = .secondaryLabel
            emptyLabel.numberOfLines = 0

            emptyLabel.font = .systemFont(
                ofSize: 15
            )

            tableView.backgroundView = emptyLabel
            tableView.separatorStyle = .none

        } else {

            tableView.backgroundView = nil
            tableView.separatorStyle = .singleLine
        }
    }

    // MARK: - Previous Month

    @IBAction func previousMonthTapped(_ sender: UIButton) {

        guard let previousMonth = calendar.date(
            byAdding: .month,
            value: -1,
            to: selectedMonth
        ) else {
            return
        }

        selectedMonth = previousMonth

        loadMonthlyExpenses()
    }

    // MARK: - Next Month

    @IBAction func nextMonthTapped(_ sender: UIButton) {

        guard let nextMonth = calendar.date(
            byAdding: .month,
            value: 1,
            to: selectedMonth
        ) else {
            return
        }

        selectedMonth = nextMonth

        loadMonthlyExpenses()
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

    // MARK: - Alert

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

extension MonthlySummaryViewController: UITableViewDataSource {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        return categoryTotals.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let identifier = "CategorySummaryCell"

        let cell = tableView.dequeueReusableCell(
            withIdentifier: identifier
        ) ?? UITableViewCell(
            style: .default,
            reuseIdentifier: identifier
        )

        let category = categoryTotals[indexPath.row]

        var content = UIListContentConfiguration.valueCell()

        content.text = category.category

        content.textProperties.font = .systemFont(
            ofSize: 16,
            weight: .medium
        )

        content.secondaryText = formatAmount(
            category.amount
        )

        content.secondaryTextProperties.color = .label

        content.secondaryTextProperties.font = .systemFont(
            ofSize: 15,
            weight: .semibold
        )

        content.image = UIImage(
            systemName: categoryIcon(
                for: category.category
            )
        )

        content.imageProperties.tintColor = .systemBlue

        content.imageProperties.maximumSize = CGSize(
            width: 24,
            height: 24
        )

        cell.contentConfiguration = content

        cell.backgroundColor =
            .secondarySystemGroupedBackground

        cell.selectionStyle = .none

        return cell
    }
}

// MARK: - UITableViewDelegate

extension MonthlySummaryViewController: UITableViewDelegate {

}
