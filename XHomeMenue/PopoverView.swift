import SwiftUI

struct PopoverView: View {
    var body: some View {
        Text("popover.placeholder")
            .multilineTextAlignment(.center)
            .padding()
            .frame(width: 360, height: 240)
            .accessibilityIdentifier("popover.placeholder")
    }
}
