
import UIKit
import CoreData

class AddExpenseViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var titleTextField: UITextField!
    @IBOutlet weak var amountTextField: UITextField!
    @IBOutlet weak var categoryButton: UIButton!
    @IBOutlet weak var datePicker: UIDatePicker!
    @IBOutlet weak var saveButton: UIButton!

    // MARK: - Properties

    var expenseToEdit: Expense?

    private let categories = [
        "Food",
        "Transport",
        "Shopping",
        "Bills",
        "Health",
        "Entertainment",
        "Other"
    ]

    private var selectedCategory: String?

    private var isEditingExpense: Bool {
        return expenseToEdit != nil
    }

    // MARK: - View Lifecycle

    override func viewDidLoad() {

        super.viewDidLoad()

        setupUI()
        setupCategories()
        setupKeyboard()
        loadExpenseData()
    }

    override func viewWillDisappear(_ animated: Bool) {

        super.viewWillDisappear(animated)

        view.endEditing(true)
    }

    // MARK: - UI Setup

    private func setupUI() {

        title = isEditingExpense
            ? "Edit Expense"
            : "Add Expense"

        view.backgroundColor = .systemGroupedBackground

        navigationItem.largeTitleDisplayMode = .never

        titleTextField.placeholder = "Enter expense title"
        titleTextField.borderStyle = .roundedRect
        titleTextField.autocapitalizationType = .sentences
        titleTextField.returnKeyType = .done

        amountTextField.placeholder = "Enter amount"
        amountTextField.borderStyle = .roundedRect
        amountTextField.keyboardType = .decimalPad

        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .compact
        datePicker.date = Date()

        // Category Button

        var categoryConfiguration = UIButton.Configuration.tinted()

        categoryConfiguration.title = "Select Category"

        categoryConfiguration.image = UIImage(
            systemName: "chevron.down"
        )

        categoryConfiguration.imagePlacement = .trailing
        categoryConfiguration.imagePadding = 8
        categoryConfiguration.cornerStyle = .medium

        categoryButton.configuration = categoryConfiguration

        // Save Button

        var saveConfiguration = UIButton.Configuration.filled()

        saveConfiguration.title = isEditingExpense
            ? "Update Expense"
            : "Save Expense"

        saveConfiguration.image = UIImage(
            systemName: "checkmark.circle"
        )

        saveConfiguration.imagePadding = 8
        saveConfiguration.baseBackgroundColor = .systemBlue
        saveConfiguration.baseForegroundColor = .white
        saveConfiguration.cornerStyle = .large

        saveButton.configuration = saveConfiguration
    }

    // MARK: - Load Existing Expense

    private func loadExpenseData() {

        guard let expense = expenseToEdit else {
            return
        }

        titleTextField.text = expense.title

        if let amount = expense.amount {

            let formatter = NumberFormatter()

            formatter.locale = Locale.current
            formatter.numberStyle = .decimal
            formatter.usesGroupingSeparator = false
            formatter.minimumFractionDigits = 2
            formatter.maximumFractionDigits = 2

            amountTextField.text = formatter.string(
                from: amount
            ) ?? amount.stringValue
        }

        selectedCategory = expense.category

        categoryButton.configuration?.title =
            expense.category ?? "Select Category"

        datePicker.date = expense.date ?? Date()
    }

    // MARK: - Category Selection

    private func setupCategories() {

        let actions = categories.map { category in

            UIAction(title: category) { [weak self] _ in

                guard let self = self else {
                    return
                }

                self.view.endEditing(true)

                self.selectedCategory = category

                self.categoryButton.configuration?.title = category
            }
        }

        categoryButton.menu = UIMenu(
            title: "Select Category",
            children: actions
        )

        categoryButton.showsMenuAsPrimaryAction = true
    }

    // MARK: - Keyboard Setup

    private func setupKeyboard() {

        titleTextField.delegate = self
        amountTextField.delegate = self

        // Remove Custom Keyboard Toolbar

        titleTextField.inputAccessoryView = nil
        amountTextField.inputAccessoryView = nil

        // Dismiss Keyboard by Tapping Outside

        let tapGesture = UITapGestureRecognizer(
            target: self,
            action: #selector(dismissKeyboard)
        )

        tapGesture.cancelsTouchesInView = false
        tapGesture.delegate = self

        view.addGestureRecognizer(tapGesture)
    }

    @objc private func dismissKeyboard() {

        view.endEditing(true)
    }

    // MARK: - Save or Update Expense

    @IBAction func saveExpenseTapped(_ sender: UIButton) {

        view.endEditing(true)

        let expenseTitle = titleTextField.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        let amountText = amountTextField.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        // Validate Title

        guard !expenseTitle.isEmpty else {

            showAlert(
                title: "Missing Title",
                message: "Please enter an expense title."
            )

            return
        }

        // Validate Amount

        let decimalSeparator = Locale.current.decimalSeparator ?? "."

        let normalizedAmount = amountText.replacingOccurrences(
            of: decimalSeparator,
            with: "."
        )

        let validAmount = normalizedAmount.range(
            of: "^[0-9]+(\\.[0-9]{1,2})?$",
            options: .regularExpression
        ) != nil

        guard validAmount,

              let amount = Decimal(
                string: normalizedAmount,
                locale: Locale(identifier: "en_US_POSIX")
              ),

              amount > 0 else {

            showAlert(
                title: "Invalid Amount",
                message: "Please enter a positive amount with up to two decimal places."
            )

            return
        }

        // Validate Category

        guard let category = selectedCategory else {

            showAlert(
                title: "Missing Category",
                message: "Please select a category."
            )

            return
        }

        // Save or Update in Core Data

        do {

            if let expense = expenseToEdit {

                // Update Existing Expense

                try CoreDataManager.shared.updateExpense(
                    expense,
                    title: expenseTitle,
                    amount: amount,
                    category: category,
                    date: datePicker.date
                )

            } else {

                // Add New Expense

                try CoreDataManager.shared.addExpense(
                    title: expenseTitle,
                    amount: amount,
                    category: category,
                    date: datePicker.date
                )
            }

            showSuccessAlert()

        } catch {

            showAlert(
                title: isEditingExpense
                    ? "Update Failed"
                    : "Save Failed",

                message: isEditingExpense
                    ? "Unable to update the expense. Please try again."
                    : "Unable to save the expense. Please try again."
            )
        }
    }

    // MARK: - Success Alert

    private func showSuccessAlert() {

        let alert = UIAlertController(

            title: isEditingExpense
                ? "Expense Updated"
                : "Expense Saved",

            message: isEditingExpense
                ? "Your expense has been updated successfully."
                : "Your expense has been saved successfully.",

            preferredStyle: .alert
        )

        alert.addAction(

            UIAlertAction(
                title: "OK",
                style: .default
            ) { [weak self] _ in

                self?.navigationController?
                    .popViewController(animated: true)
            }
        )

        present(alert, animated: true)
    }

    // MARK: - Error Alert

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

// MARK: - UITextFieldDelegate

extension AddExpenseViewController: UITextFieldDelegate {

    func textFieldShouldReturn(
        _ textField: UITextField
    ) -> Bool {

        textField.resignFirstResponder()

        return true
    }
}

// MARK: - UIGestureRecognizerDelegate

extension AddExpenseViewController: UIGestureRecognizerDelegate {

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldReceive touch: UITouch
    ) -> Bool {

        var touchedView = touch.view

        while let currentView = touchedView {

            if currentView is UITextField {

                return false
            }

            touchedView = currentView.superview
        }

        return true
    }
}
