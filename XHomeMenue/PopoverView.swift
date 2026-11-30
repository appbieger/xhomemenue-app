import SwiftUI

/// The popover's own chrome around the dashboard.
struct PopoverView<Dashboard: View>: View {
    @ViewBuilder let dashboard: Dashboard

    var body: some View {
        VStack(spacing: 0) {
            dashboard
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            Divider()
            HStack {
                Spacer()
                Button("popover.quit") {
                    NSApplication.shared.terminate(nil)
                }
                .keyboardShortcut("q")
                .accessibilityIdentifier("popover.quit")
            }
            .padding(8)
        }
        .frame(width: 400, height: 600)
    }
}
