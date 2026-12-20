import SwiftUI

/// A small picture beside its text that opens into a large one, with actions.
public struct ExpandingCard<Picture: View, Actions: View>: View {
    let title: String
    let detail: String
    @ViewBuilder let picture: Picture
    @ViewBuilder let actions: Actions
    @State private var isOpen = false
    @Namespace private var space

    public init(
        title: String, detail: String, @ViewBuilder picture: () -> Picture,
        @ViewBuilder actions: () -> Actions
    ) {
        self.title = title
        self.detail = detail
        self.picture = picture()
        self.actions = actions()
    }

    public var body: some View {
        let layout =
            isOpen
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: DS.Space.s))
            : AnyLayout(HStackLayout(spacing: DS.Space.s))
        layout {
            picture
                .frame(width: isOpen ? nil : 56, height: isOpen ? 180 : 56)
                .frame(maxWidth: isOpen ? .infinity : 56)
                .clipShape(
                    RoundedRectangle(cornerRadius: isOpen ? 18 : DS.Radius.control, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(DS.Typeface.title3)
                Text(detail).formHint()
            }
            if isOpen {
                HStack(spacing: DS.Space.xs) { actions }
                    .transition(.offset(y: 10).combined(with: .opacity))
            } else {
                Spacer(minLength: 0)
            }
        }
        .surface(padding: DS.Space.s)
        .contentShape(Rectangle())
        .onTapGesture { withAnimation(DS.Motion.flow) { isOpen.toggle() } }
        .accessibilityAction(named: isOpen ? "Close" : "Open") { isOpen.toggle() }
    }
}
