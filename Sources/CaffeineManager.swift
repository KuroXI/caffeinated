import IOKit.pwr_mgt
import SwiftUI

@MainActor
final class CaffeineManager: ObservableObject {
    @Published private(set) var isActive = false
    @Published private(set) var remaining: TimeInterval?

    private var assertionID: IOPMAssertionID = 0
    private var timer: Timer?
    private var endDate: Date?

    func activate(duration: TimeInterval?, keepDisplayAwake: Bool, allowLidClosed: Bool) {
        releaseAssertion()

        // PreventSystemSleep survives a lid close (AC power only; macOS may still
        // sleep on battery). Otherwise fall back to the idle-sleep assertions.
        let type: String
        if allowLidClosed {
            type = kIOPMAssertionTypePreventSystemSleep
        } else if keepDisplayAwake {
            type = kIOPMAssertionTypePreventUserIdleDisplaySleep
        } else {
            type = kIOPMAssertionTypePreventUserIdleSystemSleep
        }

        var id: IOPMAssertionID = 0
        let ok = IOPMAssertionCreateWithName(
            type as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            "Caffeinated is keeping your Mac awake" as CFString,
            &id
        )
        guard ok == kIOReturnSuccess else { return }

        assertionID = id
        isActive = true

        if let duration {
            endDate = Date().addingTimeInterval(duration)
            remaining = duration
            startTimer()
        } else {
            endDate = nil
            remaining = nil
        }
    }

    func deactivate() {
        releaseAssertion()
        isActive = false
        remaining = nil
        endDate = nil
    }

    private func releaseAssertion() {
        timer?.invalidate()
        timer = nil
        if assertionID != 0 {
            IOPMAssertionRelease(assertionID)
            assertionID = 0
        }
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    private func tick() {
        guard let endDate else { return }
        let left = endDate.timeIntervalSinceNow
        if left <= 0 {
            deactivate()
        } else {
            remaining = left
        }
    }
}
