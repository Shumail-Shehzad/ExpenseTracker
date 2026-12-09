# ExpenseTracker

A simple and modern iOS expense tracking application built using Swift, UIKit, Storyboard, and Core Data.

ExpenseTracker helps users manage daily expenses, organize spending by category, and review monthly spending summaries.

## Features

- Add, edit, and delete expenses
- Track total expenses
- Organize expenses by category
- Select expense dates
- Monthly expense summaries
- Previous and next month navigation
- Category-wise spending breakdown
- Permanent local data storage
- Input validation
- Delete confirmation
- Light and Dark Mode support
- Custom application icon

## Technologies Used

- Swift
- UIKit
- Storyboard
- Auto Layout
- Core Data
- MVC Architecture
- UITableView
- UINavigationController
- SF Symbols
- Foundation

## Expense Categories

- Food
- Transport
- Shopping
- Bills
- Health
- Entertainment
- Other

## Project Structure

    ExpenseTracker/
    ├── Controller/
    │   ├── ViewController.swift
    │   ├── AddExpenseViewController.swift
    │   └── MonthlySummaryViewController.swift
    ├── Manager/
    │   └── CoreDataManager.swift
    ├── Model/
    │   └── ExpenseTracker.xcdatamodeld
    ├── View/
    │   └── Base.lproj/
    │       └── Main.storyboard
    ├── Assets.xcassets/
    ├── AppDelegate.swift
    └── SceneDelegate.swift

## Data Storage

ExpenseTracker uses Core Data to store expenses locally on the device.

Each expense contains:

- Unique ID
- Title
- Amount
- Category
- Date

All saved expenses remain available after restarting the application.

## Getting Started

1. Clone or download this repository.
2. Open ExpenseTracker.xcodeproj in Xcode.
3. Select an available iPhone simulator.
4. Build and run the application.

No external libraries, API keys, or backend server are required.

## Learning Objectives

This project was developed to practice:

- UIKit application development
- Core Data CRUD operations
- MVC project organization
- Storyboard and Auto Layout
- Financial calculations using Decimal
- Date filtering and monthly summaries
- Data grouping and sorting
- Navigation between screens
- Adaptive user interfaces
- Git and GitHub version control

## Project Status

Completed and manually tested.

## Developer

Shumail Shehzad

Aspiring iOS Developer

- GitHub: https://github.com/Shumail-Shehzad
- LinkedIn: https://www.linkedin.com/in/shumail-shehzad-154942417/

## App Screenshots

### Dashboard and Expense Management

<p align="center">
  <img src="Screenshots/01-Dashboard.png" width="250" alt="Dashboard">
  <img src="Screenshots/02-AddExpense.png" width="250" alt="Add Expense">
  <img src="Screenshots/03-EditExpense.png" width="250" alt="Edit Expense">
</p>

### Monthly Summary and Dark Mode

<p align="center">
  <img src="Screenshots/04-MonthlySummary.png" width="250" alt="Monthly Summary">
  <img src="Screenshots/05-DarkMode.png" width="250" alt="Dark Mode">
</p>
