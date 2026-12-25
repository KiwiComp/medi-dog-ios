//
//  ThemeGallery.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-23.
//

#if DEBUG
    import AppDomain
    import SwiftUI

    /// Every value in the theme, for previews.
    struct ThemeGallery: View {
        var body: some View {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                colors
                shadows
                fonts
                measures
                icons
                medications
                dogFaces
            }
            .padding(AppSpacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(AppColor.text)
            .background(AppColor.background)
        }

        private var colors: some View {
            section("AppColor") {
                LazyVGrid(columns: columns(3), alignment: .leading, spacing: AppSpacing.md) {
                    swatch("background", AppColor.background)
                    swatch("raised", AppColor.raised)
                    swatch("selected", AppColor.selected)
                    swatch("popup", AppColor.popup)
                    swatch("inset", AppColor.inset)
                    swatch("panel", AppColor.panel)
                    swatch("highlight", AppColor.highlight)
                    swatch("primary", AppColor.primary)
                    swatch("danger", AppColor.danger)
                    swatch("missed", AppColor.missed)
                    swatch("bar", AppColor.bar)
                    swatch("paper", AppColor.paper)
                    swatch("text", AppColor.text)
                    swatch("textSecondary", AppColor.textSecondary)
                    swatch("textMuted", AppColor.textMuted)
                    swatch("disabled", AppColor.disabled)
                    swatch("onPrimary", AppColor.onPrimary)
                    swatch("onDanger", AppColor.onDanger)
                    swatch("onTile", AppColor.onTile)
                    swatch("error", AppColor.error)
                    swatch("onPaper", AppColor.onPaper)
                    swatch("line", AppColor.line)
                    swatch("handle", AppColor.handle)
                    swatch("scrim", AppColor.scrim)
                    swatch("card", AppColor.card)
                    swatch("tile", AppColor.tile)
                }
            }
        }

        private var shadows: some View {
            section("AppShadow") {
                LazyVGrid(columns: columns(2), spacing: AppSpacing.xxxl) {
                    sample("raisedSmall", AppColor.raised, .raisedSmall)
                    sample("raised", AppColor.raised, .raised)
                    sample("raisedLarge", AppColor.card, .raisedLarge)
                    sample("card", AppColor.card, .card)
                    sample("insetSmall", AppColor.inset, .insetSmall)
                    sample("inset", AppColor.inset, .inset)
                    sample("insetLarge", AppColor.inset, .insetLarge)
                    sample("sheet", AppColor.card, .sheet)
                    sample("popup", AppColor.popup, .popup)
                    sample("errorGlow", AppColor.inset, AppShadow.inset.adding(.errorGlow))
                    sample("paper", AppColor.paper, .paper)
                }
                .padding(AppSpacing.md)
            }
        }

        private var fonts: some View {
            section("AppFont") {
                textSample("caption", .caption)
                textSample("body", .body)
                textSample("title", .title)
                textSample("heading", .heading)
                textSample("display", .display)
                HStack(spacing: AppSpacing.lg) {
                    Text(verbatim: "regular").appFont(.body)
                    Text(verbatim: "medium").appFont(.body, weight: .medium)
                    Text(verbatim: "semibold").appFont(.body, weight: .semibold)
                }
            }
        }

        private var measures: some View {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                section("AppSpacing") {
                    bars([
                        ("xxs", AppSpacing.xxs), ("xs", AppSpacing.xs), ("sm", AppSpacing.sm),
                        ("md", AppSpacing.md), ("lg", AppSpacing.lg), ("xl", AppSpacing.xl),
                        ("xxl", AppSpacing.xxl), ("xxxl", AppSpacing.xxxl),
                    ])
                }
                section("AppControlSize") {
                    HStack(alignment: .bottom, spacing: AppSpacing.md) {
                        control("sm", AppControlSize.sm)
                        control("md", AppControlSize.md)
                        control("row", AppControlSize.row)
                        control("lg", AppControlSize.lg)
                    }
                }
                section("AppWidth") {
                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        width("md", AppWidth.md)
                        width("lg", AppWidth.lg)
                        width("xl", AppWidth.xl)
                        width("xxl", AppWidth.xxl)
                    }
                }
                section("AppIconSize") {
                    HStack(alignment: .bottom, spacing: AppSpacing.xl) {
                        icon("sm", .checkSmall, size: AppIconSize.sm)
                        icon("md", .check, size: AppIconSize.md)
                        icon("lg", .receipt, size: AppIconSize.lg)
                        icon("xl", .receiptLarge, size: AppIconSize.xl)
                    }
                }
                section("AppTileSize") {
                    HStack(alignment: .bottom, spacing: AppSpacing.lg) {
                        tile("sm", AppTileSize.sm, AppRadius.sm) {
                            Image(AppIcon.dogs.resource)
                        }
                        tile("md", AppTileSize.md, AppRadius.md) {
                            Image(AppIcon.receiptLarge.resource)
                        }
                        tile("lg", AppTileSize.lg, AppRadius.lg) {
                            Image(MedicationArt.tablet.resource)
                        }
                    }
                }
                section("AppRadius") {
                    HStack(spacing: AppSpacing.md) {
                        corner("sm", AppRadius.sm)
                        corner("md", AppRadius.md)
                        corner("lg", AppRadius.lg)
                        corner("xl", AppRadius.xl)
                    }
                }
                section("AppOpacity") {
                    HStack(spacing: AppSpacing.lg) {
                        opacity("none", 1)
                        opacity("pressed", AppOpacity.pressed)
                    }
                }
            }
        }

        private var icons: some View {
            section("AppIcon") {
                LazyVGrid(columns: columns(3), spacing: AppSpacing.lg) {
                    icon("plus", .plus)
                    icon("plusSmall", .plusSmall)
                    icon("minus", .minus)
                    icon("previous", .previous)
                    icon("next", .next)
                    icon("chevronUpDown", .chevronUpDown)
                    icon("chevronLeft", .chevronLeft)
                    icon("chevronRight", .chevronRight)
                    icon("check", .check)
                    icon("checkSmall", .checkSmall)
                    icon("close", .close)
                    icon("pencil", .pencil)
                    icon("stop", .stop)
                    icon("archive", .archive)
                    icon("expand", .expand)
                    icon("camera", .camera)
                    icon("photo", .photo)
                    icon("cameraLarge", .cameraLarge)
                    icon("photoLarge", .photoLarge)
                    icon("receiptLarge", .receiptLarge)
                    icon("receiptPaper", .receiptPaper)
                    icon("receiptPaperLines", .receiptPaperLines)
                    icon("medicine", .medicine)
                    icon("medicineFill", .medicineFill)
                    icon("receipt", .receipt)
                    icon("receiptFill", .receiptFill)
                    icon("calendar", .calendar)
                    icon("calendarFill", .calendarFill)
                    icon("dogs", .dogs)
                    icon("vet", .vet)
                    icon("food", .food)
                    icon("insurance", .insurance)
                    icon("accessory", .accessory)
                    icon("vaccination", .vaccination)
                    icon("parasite", .parasite)
                    icon("grooming", .grooming)
                    icon("other", .other)
                    icon("vetSmall", .vetSmall)
                    icon("foodSmall", .foodSmall)
                    icon("insuranceSmall", .insuranceSmall)
                    icon("medicineSmall", .medicineSmall)
                    icon("accessorySmall", .accessorySmall)
                    icon("otherSmall", .otherSmall)
                    icon("tablet", .tablet)
                    icon("capsule", .capsule)
                    icon("drop", .drop)
                    icon("syringe", .syringe)
                    icon("jar", .jar)
                }
            }
        }

        private var medications: some View {
            section("MedicationArt") {
                LazyVGrid(columns: columns(3), spacing: AppSpacing.lg) {
                    medication("tablet", .tablet)
                    medication("capsule", .capsule)
                    medication("drops", .drops)
                    medication("syringe", .syringe)
                    medication("jar", .jar)
                }
            }
        }

        private var dogFaces: some View {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                section("DogFace") {
                    LazyVGrid(columns: columns(3), spacing: AppSpacing.lg) {
                        ForEach(DogFace.allCases, id: \.self) { face in
                            dogFace("\(face)", face, .selected, on: AppColor.tile)
                        }
                    }
                }
                section("DogFaceStyle") {
                    LazyVGrid(columns: columns(3), spacing: AppSpacing.lg) {
                        dogFace("selected", .floppy, .selected, on: AppColor.tile)
                        dogFace("normal", .floppy, .normal, on: AppColor.card)
                        dogFace("archived", .floppy, .archived, on: AppColor.inset)
                    }
                }
            }
        }

        private func columns(_ count: Int) -> [GridItem] {
            Array(repeating: GridItem(.flexible(), spacing: AppSpacing.md), count: count)
        }

        private func section(
            _ name: String,
            @ViewBuilder content: () -> some View
        ) -> some View {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Text(verbatim: name).appFont(.title)
                content()
            }
        }

        private func label(_ name: String) -> some View {
            Text(verbatim: name).appFont(.caption).foregroundStyle(AppColor.textSecondary)
        }

        private func swatch(_ name: String, _ fill: some ShapeStyle) -> some View {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                    .fill(fill)
                    .stroke(AppColor.line)
                    .frame(height: AppControlSize.sm)
                label(name)
            }
        }

        private func sample(
            _ name: String,
            _ fill: some ShapeStyle,
            _ shadow: AppShadow
        ) -> some View {
            label(name)
                .frame(maxWidth: .infinity, minHeight: AppControlSize.lg)
                .appSurface(
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous),
                    fill: fill,
                    shadow: shadow
                )
        }

        private func textSample(_ name: String, _ style: AppFont) -> some View {
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                label(name)
                Text(verbatim: "Hjärttablett 2 831,50")
                    .appFont(style)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }

        private func bars(_ values: [(String, CGFloat)]) -> some View {
            HStack(alignment: .bottom, spacing: AppSpacing.md) {
                ForEach(values, id: \.0) { name, value in
                    VStack(spacing: AppSpacing.xs) {
                        AppColor.primary.frame(width: value, height: AppSpacing.md)
                        label(name)
                    }
                }
            }
        }

        private func control(_ name: String, _ height: CGFloat) -> some View {
            VStack(spacing: AppSpacing.xs) {
                Capsule().fill(AppColor.primary).frame(height: height)
                label(name)
            }
        }

        private func width(_ name: String, _ width: CGFloat) -> some View {
            HStack(spacing: AppSpacing.sm) {
                AppColor.primary.frame(width: width, height: AppSpacing.md)
                label(name)
            }
        }

        private func opacity(_ name: String, _ opacity: Double) -> some View {
            VStack(spacing: AppSpacing.xs) {
                Circle()
                    .fill(AppColor.primary)
                    .frame(width: AppControlSize.sm, height: AppControlSize.sm)
                    .opacity(opacity)
                label(name)
            }
        }

        /// The frame is the size the icon should have. The icon itself is not scaled.
        private func icon(
            _ name: String,
            _ icon: AppIcon,
            size: CGFloat = AppIconSize.xl
        ) -> some View {
            VStack(spacing: AppSpacing.xs) {
                Image(icon.resource).frame(width: size, height: size)
                label(name)
            }
        }

        private func medication(_ name: String, _ art: MedicationArt) -> some View {
            tile(name, AppTileSize.lg, AppRadius.lg) {
                Image(art.resource).accessibilityLabel(Text(art.name))
            }
        }

        private func dogFace(
            _ name: String,
            _ face: DogFace,
            _ style: DogFaceStyle,
            on fill: some ShapeStyle
        ) -> some View {
            tile(name, AppTileSize.lg, AppRadius.lg, fill: fill) {
                DogFaceView(face: face, style: style)
            }
        }

        private func tile(
            _ name: String,
            _ side: CGFloat,
            _ radius: CGFloat,
            fill: some ShapeStyle = AppColor.tile,
            @ViewBuilder content: () -> some View
        ) -> some View {
            VStack(spacing: AppSpacing.xs) {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(fill)
                    .frame(width: side, height: side)
                    .overlay { content().foregroundStyle(AppColor.onTile) }
                label(name)
            }
        }

        private func corner(_ name: String, _ radius: CGFloat) -> some View {
            VStack(spacing: AppSpacing.xs) {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(AppColor.primary)
                    .frame(height: AppTileSize.md + AppSpacing.lg)
                label(name)
            }
        }
    }

    #Preview("Light") {
        ScrollView { ThemeGallery() }
            .background(AppColor.background)
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        ScrollView { ThemeGallery() }
            .background(AppColor.background)
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        ScrollView { ThemeGallery() }
            .background(AppColor.background)
            .dynamicTypeSize(.accessibility3)
    }
#endif
