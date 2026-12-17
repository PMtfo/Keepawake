import Foundation

func waitUntil(_ condition: () -> Bool, seconds: TimeInterval) -> Bool {
    let end = Date().addingTimeInterval(seconds)
    while !condition(), Date() < end {
        RunLoop.main.run(until: Date().addingTimeInterval(0.03))
    }
    return condition()
}

precondition(WakeDuration.seconds(from: "1.5") == 5400)
precondition(WakeDuration.seconds(from: " 1,5 ") == 5400)
precondition(WakeDuration.seconds(from: "2.25") == 8100)
precondition(WakeDuration.seconds(from: "99") == 356400)
precondition(WakeDuration.seconds(from: "0") == nil)
precondition(WakeDuration.seconds(from: "100") == nil)
precondition(WakeDuration.seconds(from: "nan") == nil)
precondition(WakeDuration.seconds(from: "inf") == nil)
precondition(WakeDuration.remaining(5400) == "1:30:00")
precondition(WakeDuration.remaining(65) == "01:05")

let wake = WakeSession()
var changes = 0
wake.onChange = { changes += 1 }
wake.stop()
precondition(changes == 0, "Stopping an idle session should not refresh UI")
try wake.start()
precondition(changes == 1)
precondition(wake.isAwake && wake.remainingTime == nil)
wake.stop()
precondition(!wake.isAwake)
try wake.start(seconds: 1)
precondition(wake.isAwake && wake.remainingTime != nil)
precondition(waitUntil({ !wake.isAwake && wake.remainingTime == nil }, seconds: 4))
try wake.start(seconds: 2)
try wake.start(seconds: 2)
RunLoop.main.run(until: Date().addingTimeInterval(0.3))
precondition(wake.isAwake, "The old child exit terminated the new wake session")
wake.stop()
precondition(!wake.isAwake && wake.remainingTime == nil)
print("Duration parsing, countdown, timed expiry, replacement, and manual stop passed.")
