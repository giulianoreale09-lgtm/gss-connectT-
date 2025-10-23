
import SwiftUI
import UIKit

struct AppTheme {
    static let corner: CGFloat = 14
    static let pad: CGFloat = 16
    static let tiny: CGFloat = 8
}

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .padding()
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: AppTheme.corner).fill(.tint))
                .foregroundColor(.white)
        }
        .buttonStyle(.plain)
        .padding(.vertical, 4)
    }
}

struct SectionCard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.title3).bold()
            content
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: AppTheme.corner))
        .overlay(RoundedRectangle(cornerRadius: AppTheme.corner).strokeBorder(Color.secondary.opacity(0.15)))
        .padding(.horizontal)
        .padding(.vertical, 4)
    }
}

extension View {
    func smallFooter() -> some View {
        self.overlay(alignment: .bottom) {
            Text("developed by Giuliano")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .padding(.bottom, 6)
        }
    }
}

func lightHaptic() {
    UIImpactFeedbackGenerator(style: .light).impactOccurred()
}
