//
//  WheelPicker.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

/// Wheels for the day, month and year of a date. It fills the width it is given.
struct WheelPicker: View {
    /// `nil` until the user has turned a wheel.
    @Binding var date: CalendarDay?
    /// Where the wheels stand until then.
    let startDate: CalendarDay
    let years: ClosedRange<Int>
    /// The last day that can be chosen. The wheels turn back to it when they stop on a later one.
    var lastDate: CalendarDay? = nil
    /// Adds a glow. The text of the error is in the `FieldHeader` above.
    var hasError = false

    @State private var chosenDay = ChosenDay()
    @ScaledMetric(relativeTo: .title3) private var textHeight = AppSpacing.xxl
    @Environment(\.locale) private var locale

    var body: some View {
        let shown = date ?? startDate
        ProportionalColumns(widths: [1, 1.5, 1.2]) {
            WheelColumn(
                label: String(localized: "wheel_picker.day"),
                values: Array(1...CalendarDay.numberOfDays(inMonth: shown.month, year: shown.year)),
                selection: shown.day,
                rowHeight: rowHeight,
                title: { String($0) },
                onSelect: {
                    let day = chosenDay.select(day: $0, from: shown, last: lastDate)
                    date = day
                    return day.day
                }
            )
            // The rows mean other days when the length of the month changes.
            .id(CalendarDay.numberOfDays(inMonth: shown.month, year: shown.year))
            WheelColumn(
                label: String(localized: "wheel_picker.month"),
                values: Array(1...12),
                selection: shown.month,
                rowHeight: rowHeight,
                title: monthName,
                onSelect: {
                    let day = chosenDay.select(month: $0, from: shown, last: lastDate)
                    date = day
                    return day.month
                }
            )
            WheelColumn(
                label: String(localized: "wheel_picker.year"),
                values: Array(years),
                selection: shown.year,
                isEndless: false,
                rowHeight: rowHeight,
                title: { String($0) },
                onSelect: {
                    let day = chosenDay.select(year: $0, from: shown, last: lastDate)
                    date = day
                    return day.year
                }
            )
        }
        .frame(height: 3 * rowHeight)
        .background {
            Color.clear
                .frame(height: rowHeight)
                .appSurface(Capsule(), fill: AppColor.raised, shadow: .raisedSmall)
        }
        .padding(.horizontal, AppSpacing.sm)
        .appSurface(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous),
            fill: AppColor.inset,
            shadow: hasError ? .inset.adding(.errorGlow) : .inset
        )
    }

    /// Large text needs a taller row.
    private var rowHeight: CGFloat { max(AppControlSize.sm, textHeight + AppSpacing.sm) }

    /// A short name without the period that some languages add, such as "aug" in Swedish.
    private func monthName(_ month: Int) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        return calendar.shortStandaloneMonthSymbols[month - 1]
            .trimmingCharacters(in: CharacterSet(charactersIn: "."))
    }
}

/// Places columns next to each other, with widths in proportion to each other. It fills the width.
struct ProportionalColumns: Layout {
    let widths: [CGFloat]
    var spacing: CGFloat = 0

    func sizeThatFits(
        proposal: ProposedViewSize, subviews: Subviews, cache: inout Void
    ) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        let heights = zip(subviews, columns(in: width)).map { subview, column in
            subview.sizeThatFits(ProposedViewSize(width: column, height: proposal.height)).height
        }
        return CGSize(width: width, height: heights.max() ?? 0)
    }

    func placeSubviews(
        in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void
    ) {
        var x = bounds.minX
        for (subview, column) in zip(subviews, columns(in: bounds.width)) {
            subview.place(
                at: CGPoint(x: x, y: bounds.minY),
                proposal: ProposedViewSize(width: column, height: bounds.height)
            )
            x += column + spacing
        }
    }

    private func columns(in width: CGFloat) -> [CGFloat] {
        let available = max(width - spacing * CGFloat(widths.count - 1), 0)
        return widths.map { $0 / widths.reduce(0, +) * available }
    }
}

/// One wheel. It always stops on a value, and the selected one is in the middle.
private struct WheelColumn: View {
    let label: String
    let rows: WheelRows
    let selection: Int
    let rowHeight: CGFloat
    let title: (Int) -> String
    /// Gives the value that was selected. It is another one if the value is not allowed.
    let onSelect: (Int) -> Int

    /// The row in the middle. `nil` when no row has the selected value.
    @State private var row: Int?

    /// - Parameter isEndless: Starts over after the last value.
    init(
        label: String,
        values: [Int],
        selection: Int,
        isEndless: Bool = true,
        rowHeight: CGFloat,
        title: @escaping (Int) -> String,
        onSelect: @escaping (Int) -> Int
    ) {
        let rows = WheelRows(values: values, isEndless: isEndless)
        self.label = label
        self.rows = rows
        self.selection = selection
        self.rowHeight = rowHeight
        self.title = title
        self.onSelect = onSelect
        _row = State(initialValue: rows.row(of: selection, near: rows.count / 2))
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(0..<rows.count, id: \.self) { index in
                    let isSelected = index == row
                    Text(title(rows.value(at: index)))
                        .appFont(isSelected ? .title : .body)
                        .foregroundStyle(isSelected ? AppColor.text : AppColor.textMuted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(maxWidth: .infinity)
                        .frame(height: rowHeight)
                        .contentShape(Rectangle())
                        .onTapGesture { withAnimation { turn(to: index) } }
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.vertical, rowHeight, for: .scrollContent)
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $row)
        .sensoryFeedback(.selection, trigger: row)
        .onChange(of: row) { _, row in
            guard let row, rows.value(at: row) != selection else { return }
            _ = onSelect(rows.value(at: row))
        }
        .onChange(of: selection) { _, selection in
            if let row, rows.value(at: row) == selection { return }
            row = rows.row(of: selection, near: row ?? rows.count / 2)
        }
        .modifier(
            WheelStop(row: row) {
                guard let row, rows.value(at: row) != selection else { return }
                withAnimation { self.row = rows.row(of: selection, near: row) }
            }
        )
        // The element of a scroll view has no value and is larger than what is seen of it.
        .accessibilityHidden(true)
        .overlay { accessibilityElement }
    }

    private var accessibilityElement: some View {
        Color.clear
            .allowsHitTesting(false)
            .accessibilityElement()
            .accessibilityLabel(label)
            .accessibilityValue(title(selection))
            .accessibilityAdjustableAction { direction in
                guard let row else { return }
                switch direction {
                case .increment: turn(to: min(row + 1, rows.count - 1))
                case .decrement: turn(to: max(row - 1, 0))
                @unknown default: break
                }
            }
    }

    /// Goes directly to the closest row that is allowed.
    private func turn(to index: Int) {
        row = rows.row(of: onSelect(rows.value(at: index)), near: index)
    }
}

/// Runs an action when the user has turned a wheel and it has stopped.
private struct WheelStop: ViewModifier {
    let row: Int?
    let action: () -> Void

    @State private var numberOfStops = 0

    func body(content: Content) -> some View {
        if #available(iOS 18, *) {
            content.onScrollPhaseChange { _, phase in
                if phase == .idle { action() }
            }
        } else {
            // iOS 17 does not say when a scroll view stops, so wait until the row stays the same.
            content
                .task(id: row) {
                    do {
                        try await Task.sleep(for: .milliseconds(300))
                        numberOfStops += 1
                    } catch {
                        // The wheel is still turning, and the next row has its own task.
                    }
                }
                .onChange(of: numberOfStops) { action() }
        }
    }
}

/// The date after the user has turned a wheel, and the day the user chose last. A shorter month can
/// show an earlier day, but the chosen one comes back when the wheel has passed that month.
///
/// The date is never later than the last one that is allowed, if there is one.
struct ChosenDay {
    /// `nil` until the user turns a wheel. The date can arrive after the wheels have appeared, so
    /// the day they show before that must not be kept.
    private var day: Int?
    /// The date that the wheels gave last. If another one is shown, it has been changed in some other
    /// way, such as with a button, and the chosen day must not come back.
    private var result: CalendarDay?

    mutating func select(
        day: Int, from shown: CalendarDay, last: CalendarDay? = nil
    ) -> CalendarDay {
        let date = CalendarDay(year: shown.year, month: shown.month, day: day).limited(to: last)
        self.day = date.day
        result = date
        return date
    }

    mutating func select(
        month: Int, from shown: CalendarDay, last: CalendarDay? = nil
    ) -> CalendarDay {
        let date = CalendarDay(year: shown.year, month: month, day: keptDay(from: shown))
            .limited(to: last)
        result = date
        return date
    }

    mutating func select(
        year: Int, from shown: CalendarDay, last: CalendarDay? = nil
    ) -> CalendarDay {
        let date = CalendarDay(year: year, month: shown.month, day: keptDay(from: shown))
            .limited(to: last)
        result = date
        return date
    }

    private mutating func keptDay(from shown: CalendarDay) -> Int {
        if shown != result { day = nil }
        let kept = day ?? shown.day
        day = kept
        return kept
    }
}

extension CalendarDay {
    fileprivate func limited(to last: CalendarDay?) -> CalendarDay {
        min(self, last ?? self)
    }
}

/// The rows of one wheel. An endless wheel is a long list where the values are repeated.
struct WheelRows {
    let values: [Int]
    let count: Int

    init(values: [Int], isEndless: Bool) {
        self.values = values
        count = isEndless ? values.count * 101 : values.count
    }

    func value(at row: Int) -> Int { values[row % values.count] }

    /// The row with the value that is closest to another row. `nil` if no row has it, since the wheel
    /// would otherwise replace the value with the one in another row.
    func row(of value: Int, near other: Int) -> Int? {
        guard let index = values.firstIndex(of: value) else { return nil }
        return stride(from: index, to: count, by: values.count)
            .min { abs($0 - other) < abs($1 - other) }
    }
}

#if DEBUG
    /// Every state of `WheelPicker`, for previews.
    struct WheelPickerStates: View {
        @State private var date: CalendarDay? = CalendarDay(year: 2025, month: 6, day: 17)

        var body: some View {
            VStack(spacing: AppSpacing.xxxl) {
                WheelPicker(date: $date, startDate: Self.today, years: 1986...2026)
                WheelPicker(
                    date: .constant(CalendarDay(year: 2026, month: 12, day: 25)),
                    startDate: Self.today,
                    years: 1986...2026,
                    lastDate: Self.today,
                    hasError: true
                )
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }

        private static let today = CalendarDay(year: 2026, month: 12, day: 24)
    }

    #Preview("Light") {
        WheelPickerStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        WheelPickerStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        WheelPickerStates()
            .dynamicTypeSize(.accessibility3)
    }
#endif
