//
//  HapticFeedbackManager.swift
//  Pulse
//
//  Created by Kyle Gao on 10/27/25.
//

#if canImport(UIKit)
import UIKit
#if canImport(CoreHaptics)
import CoreHaptics
#endif

final class HapticFeedbackManager {
    static let shared = HapticFeedbackManager()

    private let supportsHaptics: Bool

    private init() {
#if canImport(CoreHaptics)
        supportsHaptics = CHHapticEngine.capabilitiesForHardware().supportsHaptics
#else
        supportsHaptics = false
#endif
    }

    func lightImpact() {
        guard supportsHaptics else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func success() {
        guard supportsHaptics else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
#endif
