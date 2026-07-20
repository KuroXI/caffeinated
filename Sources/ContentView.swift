import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var manager: CaffeineManager
    @EnvironmentObject private var updates: UpdateChecker

    @AppStorage("selectedPreset") private var selectedID = 0
    @AppStorage("keepDisplayAwake") private var keepDisplayAwake = true
    @AppStorage("allowLidClosed") private var allowLidClosed = false
    @State private var showHelp = false

    private let amber = Color(red: 0.90, green: 0.60, blue: 0.25)

    private var selected: DurationOption {
        DurationOption.presets.first { $0.id == selectedID } ?? DurationOption.presets[0]
    }

    var body: some View {
        VStack(spacing: 18) {
            cup
            status
            durations
            VStack(spacing: 10) {
                displayLine
                lidLine
            }
            footer
        }
        .padding(.top, 22)
        .padding(.bottom, 14)
        .padding(.horizontal, 22)
        .frame(width: 230)
        .overlay(alignment: .topTrailing) { help }
    }

    private var help: some View {
        Image(systemName: "questionmark.circle")
            .font(.system(size: 12))
            .foregroundStyle(showHelp ? AnyShapeStyle(.primary) : AnyShapeStyle(.tertiary))
            .padding(.top, 8)
            .padding(.trailing, 8)
            .onHover { showHelp = $0 }
            .popover(isPresented: $showHelp, arrowEdge: .bottom) {
                Text("Tap the cup to keep your Mac awake; tap it again to let it sleep. Pick how long below — ∞ stays awake until you turn it off.")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                    .frame(width: 180)
                    .padding(10)
            }
    }

    private var cup: some View {
        Button(action: toggle) {
            ZStack {
                if manager.isActive {
                    Circle()
                        .fill(RadialGradient(colors: [amber.opacity(0.35), .clear],
                                             center: .center, startRadius: 2, endRadius: 40))
                        .frame(width: 90, height: 90)
                        .blur(radius: 4)
                }
                Image(systemName: manager.isActive ? "cup.and.saucer.fill" : "cup.and.saucer")
                    .font(.system(size: 36, weight: .light))
                    .foregroundStyle(manager.isActive ? amber : .secondary)
            }
            .frame(height: 90)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(.snappy(duration: 0.25), value: manager.isActive)
    }

    private var status: some View {
        Text(statusText)
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .foregroundStyle(manager.isActive ? .primary : .secondary)
            .monospacedDigit()
            .contentTransition(.numericText())
            .animation(.default, value: statusText)
    }

    private var statusText: String {
        guard manager.isActive else { return "Sleeps normally" }
        if let r = manager.remaining { return "Awake · \(formatRemaining(r))" }
        return "Awake indefinitely"
    }

    private var durations: some View {
        HStack(spacing: 14) {
            ForEach(DurationOption.presets) { option in
                let isSel = option.id == selectedID
                Button {
                    selectedID = option.id
                    if manager.isActive { restart() }
                } label: {
                    Text(option.label)
                        .font(.system(size: 12, weight: isSel ? .semibold : .regular))
                        .foregroundStyle(isSel ? .primary : .tertiary)
                        .overlay(alignment: .bottom) {
                            Capsule()
                                .fill(amber)
                                .frame(width: 12, height: 1.5)
                                .offset(y: 5)
                                .opacity(isSel ? 1 : 0)
                        }
                }
                .buttonStyle(.plain)
            }
        }
    }

    // Lid-closed mode overrides this (display always sleeps on lid close), so
    // grey it out while that switch is on.
    private var displayLine: some View {
        switchRow(
            "Keep display on",
            isOn: Binding(
                get: { keepDisplayAwake },
                set: { keepDisplayAwake = $0; if manager.isActive { restart() } }
            ),
            enabled: manager.isActive && !allowLidClosed
        )
    }

    private var lidLine: some View {
        switchRow(
            "Keep awake with lid closed",
            isOn: Binding(
                get: { allowLidClosed },
                set: { allowLidClosed = $0; if manager.isActive { restart() } }
            ),
            enabled: manager.isActive
        )
    }

    private func switchRow(_ label: String, isOn: Binding<Bool>, enabled: Bool) -> some View {
        HStack(spacing: 10) {
            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .tint(amber)
                .controlSize(.mini)
        }
        .frame(maxWidth: .infinity)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.4)
    }

    private var footer: some View {
        VStack(spacing: 8) {
            if let v = updates.latestVersion {
                Button { NSWorkspace.shared.open(updates.releasesPage) } label: {
                    Label("Update \(v) available", systemImage: "arrow.down.circle")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(amber)
                }
                .buttonStyle(.plain)
            }
            Button("Quit") { NSApplication.shared.terminate(nil) }
                .buttonStyle(.plain)
                .font(.system(size: 11))
                .foregroundStyle(.tertiary)
        }
    }

    private func toggle() {
        manager.isActive ? manager.deactivate() : restart()
    }

    private func restart() {
        manager.activate(
            duration: selected.seconds,
            keepDisplayAwake: keepDisplayAwake,
            allowLidClosed: allowLidClosed
        )
    }
}
