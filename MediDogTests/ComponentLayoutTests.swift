//
//  ComponentLayoutTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI
import Testing

@testable import MediDog

/// Sizes that other parts of the layout depend on.
@MainActor
struct ComponentLayoutTests {
    @Test func aTopCardIsAsTallWithoutAPicker() {
        let withPicker = TopCard(title: "Dogs") {
            DropdownField(
                title: "Switch dog",
                options: [DropdownOption(id: 0, title: "Bella")],
                selection: 0
            ) { _ in }
        } content: {
            EmptyView()
        }

        #expect(height(of: TopCard(title: "Dogs")) == height(of: withPicker))
    }

    @Test func aTopCardIsAsTallWithANameAsWithATitle() {
        #expect(height(of: Self.detailCard("Dry food")) == height(of: TopCard(title: "Dogs")))
    }

    @Test(arguments: [DynamicTypeSize.large, .accessibility3])
    func aLongNameInATopCardGetsMoreLines(textSize: DynamicTypeSize) {
        func height(_ name: String) -> CGFloat {
            MediDogTests.height(of: Self.detailCard(name), textSize: textSize)
        }
        let two = "Checkup, vaccine and new tablets"
        let more = two + " for the allergy, and a visit to the dentist"

        #expect(height("Food") < height(two))
        #expect(height(two) < height(more))
    }

    private static func detailCard(_ name: String) -> some View {
        TopCard(name: name, backLabel: "Back", onBack: {}, content: { EmptyView() })
    }

    @Test func anInfoBarKeepsItsHeightWhenItsButtonsChange() {
        let icons = InfoBar(label: "Born", value: "14 May 2020") {
            IconButton(icon: .pencil, label: "Edit") {}
            IconButton(icon: .archive, label: "Archive") {}
        }
        let restore = InfoBar(label: "Born", value: "Unknown") {
            AppButton(title: "Restore", size: .small) {}
        }

        #expect(height(of: icons) == height(of: restore))
        #expect(height(of: icons) >= AppControlSize.lg)
    }

    @Test func aDropdownFieldGrowsWithItsTitleUpToALimit() {
        func width(_ title: String) -> CGFloat {
            size(
                of: DropdownField(
                    title: title,
                    options: [DropdownOption(id: 0, title: title)],
                    selection: 0
                ) { _ in }
            ).width
        }

        #expect(width("Bo") < width("Switch dog"))
        #expect(width("Switch dog") < width("Bartholomew the Great"))
        #expect(width("Bartholomew the Great") <= AppWidth.xl)
    }

    @Test(arguments: [true, false])
    func aListRowHasTheSameHeightWhenItIsDisabled(isDisabled: Bool) {
        let row = ListRow(label: "Next up", value: "Coming soon") {}.disabled(isDisabled)

        #expect(height(of: row) == AppControlSize.row)
        #expect(height(of: row, textSize: .accessibility3) > AppControlSize.row)
    }

    @Test func everyKindOfInfoBarHasTheSameHeight() {
        let pair = PairButton(
            kind: .previousNext,
            leading: PairButton.Side(label: "Previous") {},
            trailing: PairButton.Side(label: "Next") {}
        )

        #expect(
            height(of: InfoBar(label: "2026", value: "May", isLarge: true) { pair })
                == height(of: InfoBar(label: "Date", value: "Today", onTap: {}, buttons: { pair })))
        #expect(
            height(of: InfoBar(values: [InfoBarValue(label: "Dog", value: "Bella")]))
                == AppControlSize.lg)
    }

    /// The second value starts in the middle, however short the first one is.
    @Test func severalValuesInAnInfoBarAreEquallyWide() throws {
        let bar = InfoBar(values: [
            InfoBarValue(label: "A", value: "B"), InfoBarValue(label: "Date", value: "Today"),
        ])
        let width: CGFloat = 336
        let start = (width + AppSpacing.lg) / 2

        let image = try RenderedView(bar, width: width)
        func contrast(from x: CGFloat) -> Int {
            image.contrast(in: CGRect(x: x, y: AppSpacing.md, width: 40, height: 36))
        }

        #expect(image.size.width == width)
        #expect(contrast(from: start - 41) < 5)
        #expect(contrast(from: start) > 100)
    }

    @Test func aMenuIsAsTallWhenSeveralAreSelected() {
        func menu(_ selections: Set<Int>) -> DropdownMenu<Int> {
            DropdownMenu(
                options: (0..<3).map { DropdownOption(id: $0, title: "Dog \($0)") },
                selections: selections
            ) { _ in }
        }

        #expect(
            height(of: menu([]), width: AppWidth.xxl)
                == height(of: menu([0, 1, 2]), width: AppWidth.xxl))
    }

    @Test(arguments: [DynamicTypeSize.large, .accessibility5])
    func aLightTileIsAlwaysTheSameSize(textSize: DynamicTypeSize) {
        let side = AppTileSize.sm

        #expect(
            size(of: LightTile(icon: .food), textSize: textSize)
                == CGSize(width: side, height: side))
    }

    @Test(arguments: [true, false])
    func aRowWithAnIconIsAsTallAsOtherRows(hasReceipt: Bool) {
        #expect(height(of: row(detail: "Dec 21", hasReceipt: hasReceipt)) == AppControlSize.row)
    }

    /// The text is cut off instead.
    @Test func aRowAlwaysHasSpaceForTheReceipt() throws {
        let long = "Dec 21, Bartholomew the Great and Bartholomew the Small"

        func paper(_ detail: String, hasReceipt: Bool) throws -> Int {
            let view = try RenderedView(
                row(detail: detail, hasReceipt: hasReceipt), width: Self.rowWidth)
            #expect(view.size == CGSize(width: Self.rowWidth, height: AppControlSize.row))
            // Nothing else in the row is as bright as the paper.
            return stride(from: 0, to: view.size.height, by: 1).reduce(0) { count, y in
                count
                    + stride(from: 0, to: view.size.width, by: 1).count {
                        view.pixel(x: $0, y: y).brightness > 247
                    }
            }
        }

        let short = try paper("Dec 21", hasReceipt: true)
        #expect(short > 50)
        #expect(abs(try paper(long, hasReceipt: true) - short) < 20)
        #expect(try paper(long, hasReceipt: false) == 0)
    }

    private static let rowWidth: CGFloat = 280

    private func row(detail: String, hasReceipt: Bool) -> some View {
        ListRow(
            icon: .food, title: "Dry food", detail: detail, hasReceipt: hasReceipt,
            amount: "1,450.00", accessibilityLabel: "Dry food"
        ) {}
    }

    @Test(arguments: ["Choose", "Bartholomew the Great"])
    func aRegularDropdownFieldFillsTheWidth(title: String) {
        let field = DropdownField(
            title: title, size: .regular, options: [DropdownOption(id: 0, title: title)],
            selection: 0
        ) { _ in }

        #expect(size(of: field, width: 200) == CGSize(width: 200, height: AppControlSize.md))
    }

    /// The error row is always there, and the digits have the same height as the placeholder.
    @Test func nothingMovesBelowAMoneyField() {
        func field(_ text: String, error: String? = nil) -> MoneyField {
            MoneyField(
                label: "Amount", text: .constant(text), placeholder: "0.00", error: error,
                filter: { $0 })
        }

        #expect(height(of: field("")) == height(of: field("349.50")))
        #expect(height(of: field("")) == height(of: field("0", error: "Too low")))
    }

    // MARK: Screen with a list

    @Test func aListGetsTheHeightThatIsLeft() {
        #expect(listScreenHeight(list: 1000, screen: 400) == 400)
        #expect(listScreenHeight(list: 20, screen: 400) == 400)
    }

    /// There is 100 + 16 above the list, so 128 is left at 244.
    @Test func everythingScrollsWhenTheListGetsTooLittle() {
        #expect(listScreenHeight(list: 1000, screen: 244) == 244)
        #expect(listScreenHeight(list: 1000, screen: 243) == 1116)
    }

    @Test func aShortListNeedsOnlyItsOwnHeight() {
        #expect(listScreenHeight(list: 60, screen: 200) == 200)
        #expect(listScreenHeight(list: 60, screen: 170) == 176)
    }

    /// The height of a screen with something 100 high above a list.
    private func listScreenHeight(list: CGFloat, screen: CGFloat) -> CGFloat {
        height(
            of: ListScreenStack(height: screen, minListHeight: 128) {
                Color.clear.frame(height: 100)
                ScrollView { Color.clear.frame(height: list) }
            })
    }

    @Test func columnsShareTheWidthInProportion() {
        let columns = ProportionalColumns(widths: [1.4, 1], spacing: 12) {
            Color.clear.frame(height: 20)
            Color.clear.frame(height: 30)
        }

        #expect(size(of: columns, width: 252) == CGSize(width: 252, height: 30))
    }
}
