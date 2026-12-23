import SwiftUI
import UIKit

/// Sheet presenting a minimal proxy rule template for Surge / Shadowrocket / Loon / Clash.
struct AntiSnapbackRulesSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFormat: ProxyRuleFormat = .surge
    @State private var copiedToast = false
    @State private var sharedFileItem: SharedFileItem?
    @State private var exportError: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(alignment: .top, spacing: 10) {
                        SettingsIconBadge(systemName: "shield.lefthalf.filled", color: RelocTheme.emerald)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(L10n.tr("settings.title"))
                                .font(.subheadline.weight(.semibold))
                            Text("")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 2)
                }

                Section(L10n.tr("settings.title")) {
                    Picker(L10n.tr("settings.title"), selection: $selectedFormat) {
                        ForEach(ProxyRuleFormat.allCases) { format in
                            Text(format.title).tag(format)
                        }
                    }

                    Text(selectedFormat.content)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(.primary)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .environment(\.layoutDirection, .leftToRight)
                        .padding(.vertical, 4)
                }

                Section {
                    Button {
                        UIPasteboard.general.string = selectedFormat.content
                        RelocTheme.hapticSuccess()
                        copiedToast = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                            copiedToast = false
                        }
                    } label: {
                        HStack {
                            Label {
                                Text(copiedToast ? L10n.tr("common.ok") : L10n.tr("common.ok"))
                                    .foregroundStyle(copiedToast ? RelocTheme.emerald : .primary)
                            } icon: {
                                SettingsIconBadge(
                                    systemName: copiedToast ? "checkmark" : "doc.on.doc",
                                    color: copiedToast ? RelocTheme.emerald : RelocTheme.accent
                                )
                            }
                            Spacer()
                        }
                    }

                    Button {
                        RelocTheme.hapticLight()
                        do {
                            let url = try selectedFormat.writeTemporaryFile()
                            sharedFileItem = SharedFileItem(url: url)
                        } catch {
                            exportError = error.localizedDescription
                        }
                    } label: {
                        HStack {
                            Label {
                                Text(L10n.tr("common.ok"))
                                    .foregroundStyle(.primary)
                            } icon: {
                                SettingsIconBadge(systemName: "square.and.arrow.up", color: RelocTheme.violet)
                            }
                            Spacer()
                            Image(systemName: "chevron.forward")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                    }
                } footer: {
                    Text("")
                }
            }
            .navigationTitle(L10n.tr("settings.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.tr("common.close")) { dismiss() }
                }
            }
            .sheet(item: $sharedFileItem) { item in
                ActivityShareSheet(url: item.url)
            }
            .alert(L10n.tr("common.alert.title"), isPresented: Binding(
                get: { exportError != nil },
                set: { if !$0 { exportError = nil } }
            )) {
                Button(L10n.tr("common.ok"), role: .cancel) { exportError = nil }
            } message: {
                Text(exportError ?? "")
            }
        }
    }
}
