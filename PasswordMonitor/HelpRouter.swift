//
//  HelpRouter.swift
//  PasswordMonitor
//
//  Created by Kamil Popowicz on 10/12/2026.
//

import Foundation
import Combine
import PasswordMonitorCore

@MainActor
final class HelpRouter: ObservableObject {
    @Published var selectedTopic: TroubleshootingTopicID?
    @Published var selectedCategory: TroubleshootingCategory?
    @Published var navigationNonce: UUID = UUID()

    var onOpenHelpWindow: (() -> Void)?

    init() {}

    func prepareNavigation(to destination: TroubleshootingDestination) {
        switch destination {
        case .topic(let topic):
            selectedTopic = topic
            selectedCategory = nil
            navigationNonce = UUID()
        case .generalFAQ:
            selectedTopic = nil
            selectedCategory = nil
            navigationNonce = UUID()
        @unknown default:
            selectedTopic = nil
            selectedCategory = nil
            navigationNonce = UUID()
        }
    }

    func open(destination: TroubleshootingDestination) {
        prepareNavigation(to: destination)
        onOpenHelpWindow?()
    }

    func open(topic: TroubleshootingTopicID?) {
        if let topic {
            open(destination: .topic(topic))
        } else {
            open(destination: .generalFAQ)
        }
    }

    func openGeneralFAQ() {
        open(destination: .generalFAQ)
    }
}
