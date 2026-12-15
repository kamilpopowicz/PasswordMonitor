//
//  HelpCenterView.swift
//  PasswordMonitor
//
//  Created by Kamil Popowicz on 10/12/2026.
//

import SwiftUI
import AppKit
import PasswordMonitorCore

struct HelpCenterView: View {
    @EnvironmentObject private var helpRouter: HelpRouter
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var languageSettings: LanguageSettings
    @Environment(\.openWindow) private var openWindow

    @State private var searchText: String = ""
    @State private var expandedTopics: Set<TroubleshootingTopicID> = []
    @State private var highlightedTopic: TroubleshootingTopicID?
    @State private var copiedCommandID: String?

    private var filteredArticles: [FAQArticle] {
        FAQCatalog.filteredArticles(category: helpRouter.selectedCategory, query: searchText)
    }

    var body: some View {
        VStack(spacing: PMLayout.noSpacing) {
            PMWindowContentContainer {
                VStack(alignment: .leading, spacing: PMLayout.cardSpacing) {
                    headerSection
                    searchAndFilterSection
                }
                .padding(.top, PMLayout.contentPadding)
                .padding(.bottom, PMLayout.sectionSpacing)
            }

            PMWindowContentContainer {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: PMLayout.sectionSpacing) {
                            if filteredArticles.isEmpty {
                                emptyStateCard
                            } else {
                                ForEach(filteredArticles) { article in
                                    articleCard(article: article)
                                        .id(article.topic)
                                }
                            }
                        }
                        .padding(.bottom, PMLayout.contentPadding)
                    }
                    .onAppear {
                        handleNavigation(with: proxy)
                    }
                    .onChange(of: helpRouter.navigationNonce) { _, _ in
                        handleNavigation(with: proxy)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .layoutPriority(1)

            PMWindowFooterHost()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    // MARK: - Header & Controls

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: PMLayout.microSpacing) {
            Text(LanguageSettings.localizedString("help_header_title"))
                .font(.title2.weight(.bold))
                .foregroundColor(PMTheme.textPrimary)

            Text(LanguageSettings.localizedString("help_header_subtitle"))
                .font(.subheadline)
                .foregroundColor(PMTheme.textSecondary)
                .pmMultilineText()
        }
    }

    private var searchAndFilterSection: some View {
        VStack(alignment: .leading, spacing: PMLayout.compactSpacing) {
            searchField
            categoryPills
        }
    }

    private var searchField: some View {
        HStack(spacing: PMLayout.logsSearchButtonSpacing) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(PMTheme.textSecondary)
                .font(.callout)

            TextField(LanguageSettings.localizedString("help_search_placeholder"), text: $searchText)
                .textFieldStyle(.plain)
                .font(.callout)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(PMTheme.textSecondary)
                        .font(.callout)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, PMLayout.compactSpacing)
        .padding(.vertical, PMLayout.tightSpacing)
        .pmFieldPanel(strokeOpacity: PMTheme.fieldSoftStrokeOpacity)
    }

    private var categoryPills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: PMLayout.compactSpacing) {
                categoryPill(
                    titleKey: "help_category_all",
                    isSelected: helpRouter.selectedCategory == nil
                ) {
                    helpRouter.selectedCategory = nil
                }

                ForEach(TroubleshootingCategory.allCases) { category in
                    categoryPill(
                        titleKey: categoryLocalizationKey(for: category),
                        isSelected: helpRouter.selectedCategory == category
                    ) {
                        if helpRouter.selectedCategory == category {
                            helpRouter.selectedCategory = nil
                        } else {
                            helpRouter.selectedCategory = category
                        }
                    }
                }
            }
            .padding(.vertical, PMLayout.microSpacing)
        }
    }

    private func categoryPill(titleKey: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(LanguageSettings.localizedString(titleKey))
                .font(.caption.weight(isSelected ? .bold : .medium))
                .foregroundColor(isSelected ? PMTheme.textPrimary : PMTheme.textSecondary)
                .padding(.horizontal, PMControlMetrics.compactHorizontalPadding)
                .padding(.vertical, PMControlMetrics.compactVerticalPadding)
                .background(
                    RoundedRectangle(cornerRadius: PMControlMetrics.compactCornerRadius, style: .continuous)
                        .fill(isSelected ? PMTheme.accent.opacity(PMTheme.sidebarActiveFillOpacity) : PMTheme.fieldBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: PMControlMetrics.compactCornerRadius, style: .continuous)
                        .stroke(isSelected ? PMTheme.accent : PMTheme.fieldStroke, lineWidth: PMLayout.hairlineWidth)
                )
        }
        .buttonStyle(.plain)
    }

    private func categoryLocalizationKey(for category: TroubleshootingCategory) -> String {
        switch category {
        case .connectivity:
            return "help_category_connectivity"
        case .passwordChange:
            return "help_category_password_change"
        case .notifications:
            return "help_category_notifications"
        case .updates:
            return "help_category_updates"
        case .general:
            return "help_category_general"
        @unknown default:
            return "help_category_general"
        }
    }

    // MARK: - Article Cards

    private func articleCard(article: FAQArticle) -> some View {
        let isHighlighted = highlightedTopic == article.topic
        let isExpanded = expandedTopics.contains(article.topic)

        return VStack(alignment: .leading, spacing: PMLayout.controlSpacing) {
            cardHeader(article: article, isExpanded: isExpanded, isHighlighted: isHighlighted)

            if isExpanded {
                cardBody(article: article)
            }
        }
        .pmContentCard()
        .overlay(
            RoundedRectangle(cornerRadius: PMLayout.contentCardCornerRadius, style: .continuous)
                .stroke(isHighlighted ? PMTheme.accent : Color.clear, lineWidth: PMLayout.hairlineWidth)
        )
    }

    private func cardHeader(article: FAQArticle, isExpanded: Bool, isHighlighted: Bool) -> some View {
        Button {
            withAnimation(.easeInOut(duration: PMMotion.quickAnimationDuration)) {
                if isExpanded {
                    expandedTopics.remove(article.topic)
                } else {
                    expandedTopics.insert(article.topic)
                }
            }
        } label: {
            HStack(alignment: .top, spacing: PMLayout.cardSpacing) {
                Image(systemName: article.symbolName)
                    .font(.title2)
                    .foregroundColor(PMTheme.accent)
                    .frame(width: PMLayout.contentPadding, height: PMLayout.contentPadding, alignment: .center)
                    .padding(.top, PMLayout.microSpacing)

                VStack(alignment: .leading, spacing: PMLayout.microSpacing) {
                    HStack(spacing: PMLayout.compactSpacing) {
                        Text(LanguageSettings.localizedString(article.titleKey))
                            .font(.headline)
                            .foregroundColor(PMTheme.textPrimary)

                        if isHighlighted {
                            Text(LanguageSettings.localizedString("help_focused_banner"))
                                .font(.caption2.weight(.bold))
                                .foregroundColor(PMTheme.accent)
                                .padding(.horizontal, PMLayout.tightSpacing)
                                .padding(.vertical, PMLayout.microSpacing)
                                .background(
                                    Capsule()
                                        .fill(PMTheme.accent.opacity(PMTheme.accountBadgeFillOpacity))
                                )
                        }

                        Spacer(minLength: PMLayout.zeroMinLength)

                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(PMTheme.textSecondary)
                    }

                    Text(LanguageSettings.localizedString(article.summaryKey))
                        .font(.subheadline)
                        .foregroundColor(PMTheme.textSecondary)
                        .pmMultilineText()
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func cardBody(article: FAQArticle) -> some View {
        VStack(alignment: .leading, spacing: PMLayout.cardSpacing) {
            Divider()

            // Cause
            VStack(alignment: .leading, spacing: PMLayout.microSpacing) {
                Text(LanguageSettings.localizedString("help_section_cause"))
                    .font(.caption.weight(.bold))
                    .foregroundColor(PMTheme.textSecondary)
                    .textCase(.uppercase)

                Text(LanguageSettings.localizedString(article.causeKey))
                    .font(.callout)
                    .foregroundColor(PMTheme.textPrimary)
                    .pmMultilineText()
            }

            // Steps
            VStack(alignment: .leading, spacing: PMLayout.compactSpacing) {
                Text(LanguageSettings.localizedString("help_section_steps"))
                    .font(.caption.weight(.bold))
                    .foregroundColor(PMTheme.textSecondary)
                    .textCase(.uppercase)

                VStack(alignment: .leading, spacing: PMLayout.compactSpacing) {
                    ForEach(Array(article.stepKeys.enumerated()), id: \.offset) { index, stepKey in
                        HStack(alignment: .top, spacing: PMLayout.compactSpacing) {
                            Text("\(index + 1).")
                                .font(.callout.weight(.bold))
                                .foregroundColor(PMTheme.accent)
                                .frame(minWidth: PMLayout.menuBarIconSize, alignment: .trailing)

                            Text(LanguageSettings.localizedString(stepKey))
                                .font(.callout)
                                .foregroundColor(PMTheme.textPrimary)
                                .pmMultilineText()
                        }
                    }
                }
            }

            // Optional Terminal Command Snippet
            if let snippet = article.commandSnippet {
                commandSnippetBox(snippet)
            }

            // Quick Actions
            if !article.quickActions.isEmpty {
                quickActionsRow(article.quickActions)
            }
        }
    }

    private func commandSnippetBox(_ snippet: FAQCommandSnippet) -> some View {
        VStack(alignment: .leading, spacing: PMLayout.compactSpacing) {
            Text(LanguageSettings.localizedString(snippet.explanationKey))
                .font(.callout)
                .foregroundColor(PMTheme.textPrimary)
                .pmMultilineText()

            HStack(alignment: .center, spacing: PMLayout.compactSpacing) {
                Text(snippet.command)
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(PMTheme.textPrimary)
                    .textSelection(.enabled)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Button {
                    copyCommand(snippet)
                } label: {
                    HStack(spacing: PMLayout.microSpacing) {
                        Image(systemName: copiedCommandID == snippet.id ? "checkmark" : "doc.on.doc")
                        Text(LanguageSettings.localizedString(copiedCommandID == snippet.id ? "help_command_copied" : "help_command_copy"))
                    }
                }
                .pmButton(role: .secondary, size: .compact)
            }
            .padding(.horizontal, PMLayout.compactSpacing)
            .padding(.vertical, PMLayout.tightSpacing)
            .background(
                RoundedRectangle(cornerRadius: PMLayout.smallFieldCornerRadius, style: .continuous)
                    .fill(PMTheme.fieldBackground.opacity(PMTheme.fieldElevatedFillOpacity))
            )
            .overlay(
                RoundedRectangle(cornerRadius: PMLayout.smallFieldCornerRadius, style: .continuous)
                    .stroke(PMTheme.fieldStroke.opacity(PMTheme.fieldSoftStrokeOpacity), lineWidth: PMLayout.hairlineWidth)
            )

            HStack(alignment: .top, spacing: PMLayout.compactSpacing) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(PMTheme.warning)
                    .font(.callout)

                VStack(alignment: .leading, spacing: PMLayout.microSpacing) {
                    Text(LanguageSettings.localizedString("help_command_safety_title"))
                        .font(.caption.weight(.bold))
                        .foregroundColor(PMTheme.warning)

                    Text(LanguageSettings.localizedString(snippet.safetyNoteKey))
                        .font(.caption)
                        .foregroundColor(PMTheme.textSecondary)
                        .pmMultilineText()
                }
            }

            Text(LanguageSettings.localizedString(snippet.followUpKey))
                .font(.caption)
                .foregroundColor(PMTheme.textSecondary)
                .pmMultilineText()
        }
        .padding(PMLayout.compactSpacing)
        .pmFieldPanel(strokeOpacity: PMTheme.fieldSoftStrokeOpacity)
    }

    private func quickActionsRow(_ actions: [FAQQuickActionKind]) -> some View {
        PMAdaptiveActionRow(spacing: PMLayout.compactSpacing) {
            ForEach(actions, id: \.self) { action in
                Button {
                    action.perform(
                        openWindow: { id in openWindow(id: id) },
                        appState: appState
                    )
                } label: {
                    Label(LanguageSettings.localizedString(action.titleKey), systemImage: action.symbolName)
                }
                .pmButton(role: .secondary, size: .compact)
            }
        }
    }

    private var emptyStateCard: some View {
        VStack(spacing: PMLayout.cardSpacing) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 36))
                .foregroundColor(PMTheme.textSecondary)

            Text(LanguageSettings.localizedString("help_empty_search"))
                .font(.headline)
                .foregroundColor(PMTheme.textSecondary)
                .pmMultilineText(alignment: .center)

            Button {
                searchText = ""
                helpRouter.selectedCategory = nil
            } label: {
                Text(LanguageSettings.localizedString("help_show_all_topics"))
            }
            .pmButton(role: .primary, size: .compact)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PMLayout.contentPadding)
        .pmContentCard()
    }

    // MARK: - Navigation & Actions

    private func handleNavigation(with proxy: ScrollViewProxy) {
        if let topic = helpRouter.selectedTopic {
            searchText = ""
            helpRouter.selectedCategory = nil
            expandedTopics.insert(topic)
            highlightedTopic = topic
            DispatchQueue.main.async {
                withAnimation(.easeInOut(duration: PMMotion.themeTransitionDuration)) {
                    proxy.scrollTo(topic, anchor: .top)
                }
            }
        } else {
            highlightedTopic = nil
        }
    }

    private func copyCommand(_ snippet: FAQCommandSnippet) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(snippet.command, forType: .string)
        copiedCommandID = snippet.id
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            if copiedCommandID == snippet.id {
                copiedCommandID = nil
            }
        }
    }
}
