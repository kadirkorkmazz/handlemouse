import AppKit
import HandleMouseCore
import SwiftUI

struct SettingsView: View {
    @ObservedObject var store: SettingsStore
    @State var conflicts = ConflictingApps.running()
    /// Set when the user picks the custom preset while the actions still equal a preset.
    @State private var customChosen = false
    @State private var confirmingReset = false

    var body: some View {
        Form {
            thumbSection
            Section(strings.otherButtons) {
                ActionRow(strings.forwardButton, $store.settings.forward)
                ActionRow(strings.backButton, $store.settings.back)
                ActionRow(strings.wheelButton, $store.settings.middle)
            }
            wheelSection
            Section(strings.thumbWheel) {
                Toggle(strings.reverseDirection, isOn: $store.settings.thumbWheel.reversed)
                SpeedRow(speed: $store.settings.thumbWheel.speed, stops: [0.05, 0.1, 0.15, 0.2, 0.25, 0.35, 0.5, 0.75, 1, 1.5, 2])
            }
            Section {
                Picker(strings.languagePicker, selection: $store.language) {
                    Text(strings.systemLanguage).tag(Language?.none)
                    ForEach(Language.allCases, id: \.self) { Text($0.name).tag(Language?.some($0)) }
                }
                Button(strings.restoreDefaults + "…") { confirmingReset = true }
            }
        }
        .formStyle(.grouped)
        .environment(\.strings, strings)
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
            conflicts = .running()
        }
        .confirmationDialog(strings.restoreDefaultsQuestion, isPresented: $confirmingReset) {
            Button(strings.restoreDefaults, role: .destructive) {
                customChosen = false
                store.settings = Settings()
            }
            Button(strings.cancel, role: .cancel) {}
        }
    }

    private var strings: Strings { store.strings }

    private var thumbSection: some View {
        Section(strings.thumbButton) {
            if conflicts.optionsPlus {
                WarningRow(strings.optionsPlusWarning)
            }
            Picker(strings.preset, selection: preset) {
                ForEach(ThumbPreset.allCases) { Text(strings.title($0)).tag(ThumbPreset?.some($0)) }
                Text(strings.customPreset).tag(ThumbPreset?.none)
            }
            ActionRow(strings.swipeLeft, $store.settings.thumb.left)
            ActionRow(strings.swipeRight, $store.settings.thumb.right)
            ActionRow(strings.swipeUp, $store.settings.thumb.up)
            ActionRow(strings.swipeDown, $store.settings.thumb.down)
            ActionRow(strings.click, $store.settings.thumb.click)
            LabeledContent(strings.sensitivity) {
                Slider(value: sensitivity) {
                    Text(strings.sensitivity)
                } minimumValueLabel: {
                    Text(strings.lowSensitivity)
                } maximumValueLabel: {
                    Text(strings.highSensitivity)
                }
                .labelsHidden()
                .frame(width: sliderWidth)
            }
        }
    }

    private var wheelSection: some View {
        Section(strings.wheel) {
            if conflicts.linearMouse, !(store.settings.wheel.isNoOp && store.settings.thumbWheel.isNoOp) {
                WarningRow(strings.linearMouseWarning)
            }
            Toggle(strings.reverseDirection, isOn: $store.settings.wheel.reversed)
            SpeedRow(speed: $store.settings.wheel.speed, stops: [0.25, 0.5, 0.75, 1, 1.25, 1.5, 2, 3, 4])
            Toggle(strings.smoothScrolling, isOn: $store.settings.wheel.smooth)
            VStack(alignment: .leading) {
                Picker(strings.wheelMode, selection: $store.settings.wheelMode) {
                    ForEach(WheelMode.allCases, id: \.self) { Text(strings.title($0)) }
                }
                if let wheelModeNote {
                    Text(wheelModeNote).font(.callout).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var wheelModeNote: String? {
        switch store.wheelModeStatus {
        case .notConnected: strings.mouseNotConnected
        case .notPermitted: strings.inputMonitoringNeeded
        case .failed: strings.wheelModeFailed
        case .applied, nil: nil
        }
    }

    /// Nil is the custom preset.
    private var preset: Binding<ThumbPreset?> {
        Binding {
            customChosen ? nil : ThumbPreset(matching: store.settings.thumb)
        } set: { choice in
            customChosen = choice == nil
            if let choice { store.settings.thumb = choice.actions }
        }
    }

    private var sensitivity: Binding<Double> {
        Binding {
            Sensitivity.value(threshold: store.settings.swipeThreshold)
        } set: {
            store.settings.swipeThreshold = Sensitivity.threshold(value: $0)
        }
    }
}

extension EnvironmentValues {
    private struct StringsKey: EnvironmentKey {
        static let defaultValue = Strings(.english)
    }

    var strings: Strings {
        get { self[StringsKey.self] }
        set { self[StringsKey.self] = newValue }
    }
}

private let sliderWidth: CGFloat = 230

/// Maps the swipe threshold to a 0...1 slider where more is more sensitive. Logarithmic,
/// because 20 → 30 px feels like a big change and 190 → 200 px like none.
enum Sensitivity {
    private static let smallest = Double(Settings.swipeThresholdRange.lowerBound)
    private static let largest = Double(Settings.swipeThresholdRange.upperBound)

    static func value(threshold: Int) -> Double {
        log(largest / Double(threshold)) / log(largest / smallest)
    }

    static func threshold(value: Double) -> Int {
        Int((largest * pow(smallest / largest, value)).rounded())
    }
}

// MARK: - Rows

private struct ActionRow: View {
    @Environment(\.strings) private var strings
    let title: String
    @Binding var action: Action

    init(_ title: String, _ action: Binding<Action>) {
        self.title = title
        _action = action
    }

    var body: some View {
        LabeledContent(title) {
            HStack {
                if action.kind == .customShortcut {
                    ShortcutRecorder(label: title, shortcut: $action.shortcut).fixedSize()
                }
                Picker(title, selection: $action.kind) {
                    ForEach(ActionGroup.allCases, id: \.self) { group in
                        Section(group.title(strings)) {
                            ForEach(group.kinds) { Text(strings.title($0)) }
                        }
                    }
                }
                .labelsHidden()
                .fixedSize()
            }
        }
    }
}

private enum ActionGroup: CaseIterable {
    case windows, navigation, media, other

    func title(_ strings: Strings) -> String {
        switch self {
        case .windows: strings.windowActions
        case .navigation: strings.navigationActions
        case .media: strings.mediaActions
        case .other: strings.otherActions
        }
    }

    var kinds: [Action.Kind] { Action.Kind.allCases.filter { Self(containing: $0) == self } }

    /// A switch, so that a new action cannot be left out of the menu unnoticed.
    private init(containing kind: Action.Kind) {
        switch kind {
        case .spaceLeft, .spaceRight, .missionControl, .appExpose, .showDesktop: self = .windows
        case .smartZoom, .back, .forward, .middleClick: self = .navigation
        case .playPause, .previousTrack, .nextTrack, .volumeUp, .volumeDown, .mute: self = .media
        case .screenshot, .customShortcut, .nothing: self = .other
        }
    }
}

private struct SpeedRow: View {
    @Environment(\.strings) private var strings
    @Binding var speed: Double
    /// Fixed stops make exactly 1x easy to hit.
    let stops: [Double]

    var body: some View {
        // Not LabeledContent: it aligns text baselines, which a slider with tick marks does not have.
        HStack {
            Text(strings.speed).accessibilityHidden(true)
            Spacer()
            Slider(value: stop, in: 0...Double(stops.count - 1), step: 1) { Text(strings.speed) }
                .labelsHidden()
                .accessibilityValue(text)
                .frame(width: sliderWidth - 50)
            Text(text)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: 42, alignment: .trailing)
                .accessibilityHidden(true)
        }
    }

    private var text: String { strings.speedValue(speed) }

    private var stop: Binding<Double> {
        Binding {
            let nearest = stops.indices.min { abs(stops[$0] - speed) < abs(stops[$1] - speed) }
            return Double(nearest ?? 0)
        } set: {
            speed = stops[Int($0.rounded())]
        }
    }
}

private struct WarningRow: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Label {
            Text(text)
        } icon: {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.yellow)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Other apps

/// Apps that handle the same mouse input.
struct ConflictingApps {
    var linearMouse = false
    var optionsPlus = false

    static func running() -> ConflictingApps {
        func isRunning(_ id: String) -> Bool {
            !NSRunningApplication.runningApplications(withBundleIdentifier: id).isEmpty
        }
        // The background agent takes the thumb button, whether or not the Options+ window is open.
        return ConflictingApps(linearMouse: isRunning("com.lujjjh.LinearMouse"), optionsPlus: isRunning("com.logi.cp-dev-mgr"))
    }
}
