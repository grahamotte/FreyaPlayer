import SwiftUI

struct ServerManagementHomeSection: View {
    @Binding var showsContinueWatching: Bool

    var body: some View {
        Section {
            if PlatformMetadata.isTV {
                HStack(spacing: PlatformMetadata.controlSpacing) {
                    Text("Continue Watching")
                        .lineLimit(1)
                        .foregroundStyle(showsContinueWatching ? AppTheme.primaryText : AppTheme.secondaryText)

                    Spacer(minLength: 0)

                    Button(showsContinueWatching ? "Shown" : "Hidden") {
                        showsContinueWatching.toggle()
                    }
                    .buttonStyle(.glass)
                    .accessibilityLabel(showsContinueWatching ? "Hide Continue Watching" : "Show Continue Watching")
                }
            } else {
                Toggle("Continue Watching", isOn: $showsContinueWatching)
                    .tint(AppTheme.positive)
            }
        } header: {
            Text("Home")
        } footer: {
            Text("Shows what you've started from every visible library, most recently played first.")
        }
    }
}
