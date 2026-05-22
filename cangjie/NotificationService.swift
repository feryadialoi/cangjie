//
//  NotificationService.swift
//  cangjie
//

import Foundation
import UserNotifications

class NotificationService {
    static let shared = NotificationService()

    private let studyReminderID = "daily_study_reminder"
    private let characterReminderID = "daily_character"

    private init() {}

    // MARK: - Permission

    func requestPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async { completion(granted) }
        }
    }

    var isAuthorized: Bool {
        var result = false
        let semaphore = DispatchSemaphore(value: 0)
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            result = settings.authorizationStatus == .authorized
            semaphore.signal()
        }
        semaphore.wait()
        return result
    }

    // MARK: - Schedule

    func scheduleAll(hour: Int, minute: Int, character: String, pinyin: String) {
        cancelAll()
        guard isAuthorized else { return }
        scheduleStudyReminder(hour: hour, minute: minute)
        scheduleCharacterNotification(hour: hour, minute: minute + 1, character: character, pinyin: pinyin)
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [
            studyReminderID, characterReminderID
        ])
    }

    // MARK: - Study reminder

    private func scheduleStudyReminder(hour: Int, minute: Int) {
        let content = UNMutableNotificationContent()
        content.title = "时候学习了 · Time to study"
        content.body = "Your daily character is waiting. Keep your streak alive! 🔥"
        content.sound = .default

        var components = DateComponents()
        components.hour = hour
        components.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: studyReminderID, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Daily character notification

    private func scheduleCharacterNotification(hour: Int, minute: Int, character: String, pinyin: String) {
        let content = UNMutableNotificationContent()
        content.title = "今日汉字 · Today's Character"
        content.body = "\(character)  \(pinyin) — tap to explore"
        content.sound = .default
        content.userInfo = ["character": character]

        var components = DateComponents()
        components.hour = hour
        components.minute = minute % 60
        if minute >= 60 { components.hour = (hour + 1) % 24 }

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: characterReminderID, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}
