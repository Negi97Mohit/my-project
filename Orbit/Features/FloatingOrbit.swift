import SwiftUI

/// Draggable floating button that expands into the app's navigation menu.
/// Snaps to the nearest side edge after a drag and opens toward the side
/// of the screen that has room.
struct FloatingOrbit: View {
    @Binding var selection: OrbitSection
    let badge: Int

    @State private var expanded = false
    @State private var anchor: CGPoint?
    @GestureState private var drag: CGSize = .zero

    private let size: CGFloat = 56
    private let edgeMargin: CGFloat = 12
    private let itemHeight: CGFloat = 46
    private let menuWidth: CGFloat = 176

    private var menuHeight: CGFloat {
        let count = CGFloat(OrbitSection.allCases.count)
        return count * itemHeight + (count - 1) * 6 + 16
    }

    var body: some View {
        GeometryReader { geo in
            let bounds = geo.size
            let insets = geo.safeAreaInsets
            let home = CGPoint(
                x: bounds.width - size / 2 - edgeMargin,
                y: bounds.height - insets.bottom - size / 2 - 24
            )
            let base = anchor ?? home
            let position = clamp(
                CGPoint(x: base.x + drag.width, y: base.y + drag.height),
                bounds: bounds,
                insets: insets
            )
            let onRight = position.x > bounds.width / 2
            let opensAbove = position.y > insets.top + menuHeight + size + 24

            ZStack {
                if expanded {
                    Color.black.opacity(0.001)
                        .contentShape(Rectangle())
                        .onTapGesture { collapse() }
                        .ignoresSafeArea()

                    menu
                        .position(
                            x: position.x + (onRight ? -(menuWidth / 2 - size / 2) : (menuWidth / 2 - size / 2)),
                            y: position.y + (opensAbove ? -(menuHeight / 2 + size / 2 + 10) : (menuHeight / 2 + size / 2 + 10))
                        )
                        .transition(.scale(scale: 0.85, anchor: opensAbove ? .bottom : .top).combined(with: .opacity))
                }

                orb
                    .position(position)
                    .gesture(
                        DragGesture(minimumDistance: 6)
                            .updating($drag) { value, state, _ in state = value.translation }
                            .onEnded { value in
                                let end = clamp(
                                    CGPoint(x: base.x + value.translation.width, y: base.y + value.translation.height),
                                    bounds: bounds,
                                    insets: insets
                                )
                                let snapX = end.x > bounds.width / 2
                                    ? bounds.width - size / 2 - edgeMargin
                                    : size / 2 + edgeMargin
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                    anchor = CGPoint(x: snapX, y: end.y)
                                }
                            }
                    )
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.82), value: expanded)
        }
        .ignoresSafeArea()
    }

    private var orb: some View {
        Button {
            toggle()
        } label: {
            ZStack(alignment: .topTrailing) {
                Image(systemName: expanded ? "xmark" : selection.symbol)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.primary)
                    .frame(width: size, height: size)
                    .background(.regularMaterial, in: Circle())
                    .overlay(Circle().strokeBorder(.white.opacity(0.25), lineWidth: 0.5))
                    .shadow(color: .black.opacity(0.18), radius: 12, y: 6)
                    .contentTransition(.symbolEffect(.replace))

                if badge > 0 && !expanded {
                    Text(badge > 99 ? "99+" : "\(badge)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 5)
                        .frame(minWidth: 18, minHeight: 18)
                        .background(Color.red, in: Capsule())
                        .offset(x: 4, y: -4)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(expanded ? "Close menu" : "Open menu")
    }

    private var menu: some View {
        VStack(spacing: 6) {
            ForEach(OrbitSection.allCases) { item in
                Button {
                    selection = item
                    collapse()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: item.symbol)
                            .font(.system(size: 16, weight: .semibold))
                            .frame(width: 22)
                        Text(item.title)
                            .font(.subheadline.weight(.medium))
                            .lineLimit(1)
                        Spacer(minLength: 0)
                        if item == selection {
                            Image(systemName: "checkmark")
                                .font(.caption.weight(.bold))
                        }
                    }
                    .padding(.horizontal, 14)
                    .frame(height: itemHeight)
                    .frame(maxWidth: .infinity)
                    .background(
                        item == selection ? Color.accentColor.opacity(0.15) : Color.clear,
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .frame(width: menuWidth, height: menuHeight)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(.white.opacity(0.2), lineWidth: 0.5))
        .shadow(color: .black.opacity(0.18), radius: 18, y: 8)
    }

    private func toggle() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        expanded.toggle()
    }

    private func collapse() {
        expanded = false
    }

    private func clamp(_ point: CGPoint, bounds: CGSize, insets: EdgeInsets) -> CGPoint {
        let minX = size / 2 + edgeMargin
        let maxX = bounds.width - size / 2 - edgeMargin
        let minY = insets.top + size / 2 + 8
        let maxY = bounds.height - insets.bottom - size / 2 - 8
        return CGPoint(
            x: min(max(point.x, minX), maxX),
            y: min(max(point.y, minY), maxY)
        )
    }
}
