import SwiftUI

struct PopoverView: View {
    var body: some View {
        VStack(spacing: 0) {
            Text("popover.placeholder")
                .multilineTextAlignment(.center)
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("popover.placeholder")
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
        .frame(width: 360, height: 240)
    }
}
