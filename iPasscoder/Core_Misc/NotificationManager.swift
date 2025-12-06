//
//  NotificationManager.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/20/25.
//

import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()

    // Array of 20 different notification messages
    private let reminderMessages: [String] = [
        "Don't forget to keep your digital life secure with iPasscoder.",
        "How are your passcodes doing? iPasscoder is here to help.",
        "Keeping your passcodes strong is a great habit!",
        "Your iPasscoder vault is ready for you.",
        "Time for a Passcode Health Check? Generate a new, strong passcode today!",
        "Security is a journey, not a destination. Keep it up!",
        "A strong passcode is your first line of defense.",
        "Stay one step ahead of threats with a secure passcode.",
        "Your digital safety is important. Let's keep your accounts protected.",
        "When was the last time you updated your passcodes?",
        "Create a passcode that's hard to guess but easy for you to remember.",
        "Secure your accounts with a unique passcodes for each service.",
        "Let's make sure your digital footprint is as secure as possible.",
        "A quick reminder to check on your passcodes security.",
        "Keep your personal information safe with strong passcodes.",
        "Your security is our priority. Let us know if you need help.",
        "A great day to strengthen your online security!",
        "Stay vigilant and keep your passcodes up to date.",
        "Your digital vault is waiting for you. Come check on it!",
        "Let's work together to keep your online accounts safe."
    ]

    private init() {}

    // 1. Request user permission for notifications
    func requestAuthorization() {
        let options: UNAuthorizationOptions = [.alert, .badge, .sound]
        UNUserNotificationCenter.current().requestAuthorization(options: options) { success, error in
            if let error = error {
                print("Error requesting notification authorization: \(error.localizedDescription)")
            } else if success {
                print("Notification permission granted.")
            } else {
                print("Notification permission denied.")
            }
        }
    }

    // 2. Schedule randomized reminders for the next 20 days
    // Random times for all days except Friday, which is always at 9 AM
    func scheduleReminders() {
        cancelNotifications() // Clear any previously scheduled notifications

        // Shuffle the messages before scheduling
        let shuffledMessages = reminderMessages.shuffled()

        for (index, message) in shuffledMessages.enumerated() {
            let content = UNMutableNotificationContent()
            content.title = "iPasscoder"
            content.body = message
            content.sound = UNNotificationSound(named: UNNotificationSoundName(rawValue: "custom_notification.aiff"))

            // Schedule notifications to fire every day for the next 20 days
            guard let triggerDate = Calendar.current.date(byAdding: .day, value: index, to: Date()) else { continue }
            
            var dateComponents = Calendar.current.dateComponents([.year, .month, .day, .weekday], from: triggerDate)
            
            // Check if it's Friday (weekday == 6 in Swift, where Sunday = 1)
            if dateComponents.weekday == 6 {
                // Friday: Always at 9 AM
                dateComponents.hour = 9
                dateComponents.minute = 0
            } else {
                // Other days: Random time between 7 AM and 9 PM
                dateComponents.hour = Int.random(in: 7...21)
                dateComponents.minute = Int.random(in: 0...59)
            }

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)

            let request = UNNotificationRequest(
                identifier: "ipasscoder-reminder-\(index)",
                content: content,
                trigger: trigger
            )

            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling notification: \(error.localizedDescription)")
                } else {
                    let weekdayName = self.getWeekdayName(from: dateComponents.weekday)
                    let hour = dateComponents.hour ?? 0
                    let minute = dateComponents.minute ?? 0
                    print("Notification \(index + 1) scheduled for \(weekdayName) at \(hour):\(String(format: "%02d", minute))")
                }
            }
        }
        print("\(shuffledMessages.count) reminders scheduled (Fridays at 9 AM, other days at random times).")
    }
    
    // Helper function to get weekday name for logging
    private func getWeekdayName(from weekday: Int?) -> String {
        guard let weekday = weekday else { return "Unknown" }
        let weekdays = ["", "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
        return weekdays[weekday]
    }

    // 3. A function to cancel notifications
    func cancelNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("All pending notifications cancelled.")
    }
}
