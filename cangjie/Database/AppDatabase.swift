//
//  AppDatabase.swift
//  cangjie
//

import Foundation
import GRDB

final class AppDatabase {
    static let shared: AppDatabase = {
        guard let url = Bundle.main.url(forResource: "cangjie", withExtension: "sqlite") else {
            fatalError("cangjie.sqlite not found in bundle")
        }
        // Always copy fresh from bundle — ensures DB schema stays in sync with app version
        let tmpURL = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("cangjie_readonly.sqlite")
        try? FileManager.default.removeItem(at: tmpURL)
        try! FileManager.default.copyItem(at: url, to: tmpURL)
        let queue = try! DatabaseQueue(path: tmpURL.path)
        return AppDatabase(queue)
    }()

    let queue: DatabaseQueue

    private init(_ queue: DatabaseQueue) {
        self.queue = queue
    }
}
