import Cocoa
import UserNotifications

// ---- Settings ----
let workInterval: TimeInterval = Double(ProcessInfo.processInfo.environment["EYEBREAK_SECONDS"] ?? "") ?? 20 * 60   // active time before a reminder
let breakIdle: TimeInterval = 60           // this much inactivity counts as a break
let pollEvery: TimeInterval = 5

final class Reminder: NSObject, UNUserNotificationCenterDelegate {
    var active: TimeInterval = 0
    var last = Date()
    var timer: Timer?
    var authorized = false

    func start() {
        let c = UNUserNotificationCenter.current()
        c.delegate = self
        c.requestAuthorization(options: [.alert, .sound]) { ok, err in
            NSLog("notification auth: \(ok) \(err?.localizedDescription ?? "")")
            self.authorized = ok
            if CommandLine.arguments.contains("--test") { DispatchQueue.main.async { self.send() } }
        }
        let nc = NSWorkspace.shared.notificationCenter
        for n in [NSWorkspace.willSleepNotification, NSWorkspace.screensDidSleepNotification,
                  NSWorkspace.sessionDidResignActiveNotification] {
            nc.addObserver(forName: n, object: nil, queue: .main) { _ in self.reset() }
        }
        DistributedNotificationCenter.default().addObserver(
            forName: .init("com.apple.screenIsLocked"), object: nil, queue: .main) { _ in self.reset() }

        timer = Timer.scheduledTimer(withTimeInterval: pollEvery, repeats: true) { _ in self.tick() }
    }

    func reset() { active = 0; last = Date() }

    func idleSeconds() -> TimeInterval {
        CGEventSource.secondsSinceLastEventType(.combinedSessionState,
                                                eventType: CGEventType(rawValue: ~0)!)
    }

    func tick() {
        let now = Date()
        let dt = now.timeIntervalSince(last)
        last = now
        if dt > pollEvery * 3 { active = 0; return }      // Mac was asleep / app was suspended
        if idleSeconds() >= breakIdle { active = 0; return } // you took a break
        active += dt
        if active >= workInterval { send(); active = 0 }
    }

    func fallback(_ title: String, _ body: String) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        p.arguments = ["-e", "display notification \"\(body)\" with title \"\(title)\" sound name \"Glass\""]
        try? p.run()
    }

    func send() {
        let title = "Time for a break 👀"
        let body = "20/20/20: look at something 20 feet (6 m) away for 20 seconds."
        if !authorized { fallback(title, body); return }
        let content = UNMutableNotificationContent()
        content.title = "Time for a break 👀"
        content.body = "20/20/20: look at something 20 feet (6 m) away for 20 seconds."
        content.sound = .default
        content.interruptionLevel = .timeSensitive
        let req = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(req) { e in
            if let e = e { NSLog("notify failed: \(e)") }
        }
    }

    // Show banner even if app is considered foreground
    func userNotificationCenter(_ c: UNUserNotificationCenter, willPresent n: UNNotification,
                                withCompletionHandler h: @escaping (UNNotificationPresentationOptions) -> Void) {
        h([.banner, .sound])
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)   // no Dock icon, no menu bar
let r = Reminder()
r.start()
app.run()
