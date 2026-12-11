//
//  AppDelegate.swift
//  ExpenseTracker
//
//  Created by Sanwal on 09/12/2026.
//

import UIKit
import CoreData

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    // MARK: - Application Lifecycle

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions:
        [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        // Initialize Core Data at application launch.

        _ = persistentContainer

        return true
    }

    // MARK: - UISceneSession Lifecycle

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {

        return UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: connectingSceneSession.role
        )
    }

    func application(
        _ application: UIApplication,
        didDiscardSceneSessions sceneSessions: Set<UISceneSession>
    ) {

    }

    // MARK: - UI Testing Configuration

    private var isUITesting: Bool {

        let requested = ProcessInfo.processInfo.arguments
            .contains("-UITesting")

        #if DEBUG

        return requested

        #else

        if requested {

            fatalError("UI testing requires Debug configuration.")
        }

        return false

        #endif
    }

    // MARK: - Core Data Stack

    lazy var persistentContainer: NSPersistentContainer = {

        let container = NSPersistentContainer(
            name: "ExpenseTracker"
        )

        let testingMode = isUITesting

        print("UI Testing Requested: \(testingMode)")

        if testingMode {

            let description = NSPersistentStoreDescription()

            description.type = NSInMemoryStoreType

            description.shouldAddStoreAsynchronously = false

            container.persistentStoreDescriptions = [
                description
            ]
        }

        container.loadPersistentStores { description, error in

            if let error = error as NSError? {

                fatalError(
                    "Unresolved error \(error), \(error.userInfo)"
                )
            }

            print("Core Data Store Type: \(description.type)")
        }

        // Verify the actual loaded storage.

        let stores = container
            .persistentStoreCoordinator
            .persistentStores

        if testingMode {

            guard !stores.isEmpty,
                  stores.allSatisfy({
                      $0.type == NSInMemoryStoreType
                  }) else {

                fatalError(
                    "UI testing must use in-memory storage."
                )
            }

            print("Core Data: UI Testing Mode - In-Memory Storage")

        } else {

            print("Core Data: Normal Mode - Persistent Storage")
        }

        return container

    }()

    // MARK: - Core Data Saving Support

    func saveContext() {

        let context = persistentContainer.viewContext

        if context.hasChanges {

            do {

                try context.save()

            } catch {

                let nsError = error as NSError

                fatalError(
                    "Unresolved error \(nsError), \(nsError.userInfo)"
                )
            }
        }
    }
}
