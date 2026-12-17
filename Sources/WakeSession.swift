import Foundation

enum WakeDuration {
    static func seconds(from input: String) -> Int? {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let hours = Double(trimmed) ?? Double(trimmed.replacingOccurrences(of: ",", with: "."))
        guard let hours, hours.isFinite, hours > 0, hours <= 99 else { return nil }
        return max(1, Int((hours * 3600).rounded()))
    }

    static func remaining(_ seconds: Int) -> String {
        let minutes = seconds / 60 % 60
        let secondsPart = seconds % 60
        let hours = seconds / 3600
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secondsPart)
        }
        return String(format: "%02d:%02d", minutes, secondsPart)
    }
}

final class WakeSession {
    private var process: Process?
    private var endTime: Date?
    private var timer: Timer?
    var onChange: (() -> Void)?

    var isAwake: Bool { process?.isRunning ?? false }

    var remainingTime: String? {
        guard let endTime else { return nil }
        return WakeDuration.remaining(max(0, Int(endTime.timeIntervalSinceNow.rounded(.up))))
    }

    func start(seconds: Int? = nil) throws {
        let child = Process()
        child.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        var arguments = ["-i", "-d", "-s", "-w", String(ProcessInfo.processInfo.processIdentifier)]
        if let seconds {
            arguments += ["-t", String(seconds)]
        }
        child.arguments = arguments
        child.terminationHandler = { [weak self] exited in
            DispatchQueue.main.async { [weak self] in
                guard let self, self.process === exited else { return }
                self.stop()
            }
        }
        try child.run()
        // Keep the previous session alive if launching its replacement fails.
        clearSession()
        process = child

        if let seconds {
            endTime = Date().addingTimeInterval(TimeInterval(seconds))
            let countdown = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
                self?.onChange?()
            }
            RunLoop.main.add(countdown, forMode: .common)
            timer = countdown
        }
        onChange?()
    }

    func stop() {
        guard process != nil else { return }
        clearSession()
        onChange?()
    }

    private func clearSession() {
        let child = process
        process = nil
        endTime = nil
        timer?.invalidate()
        timer = nil
        if let child, child.isRunning {
            child.terminate()
        }
    }

    deinit {
        clearSession()
    }
}
