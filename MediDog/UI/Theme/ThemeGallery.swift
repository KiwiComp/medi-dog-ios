//
//  ThemeGallery.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-23.
//

#if DEBUG
    import SwiftUI

    /// Every value in the theme, for previews.
    struct ThemeGallery: View {
        var body: some View {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                colors
                shadows
                fonts
                measures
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
                    swatch("text", AppColor.text)
                    swatch("textSecondary", AppColor.textSecondary)
                    swatch("textMuted", AppColor.textMuted)
                    swatch("disabled", AppColor.disabled)
                    swatch("onPrimary", AppColor.onPrimary)
                    swatch("onDanger", AppColor.onDanger)
                    swatch("onTile", AppColor.onTile)
                    swatch("error", AppColor.error)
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
                section("AppIconSize") {
                    HStack(alignment: .bottom, spacing: AppSpacing.xl) {
                        icon("sm", AppIconSize.sm)
                        icon("md", AppIconSize.md)
                        icon("lg", AppIconSize.lg)
                        icon("xl", AppIconSize.xl)
                    }
                }
                section("AppTileSize") {
                    HStack(alignment: .bottom, spacing: AppSpacing.lg) {
                        tile("sm", AppTileSize.sm, AppRadius.sm)
                        tile("md", AppTileSize.md, AppRadius.md)
                        tile("lg", AppTileSize.lg, AppRadius.lg)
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

        private func icon(_ name: String, _ size: CGFloat) -> some View {
            VStack(spacing: AppSpacing.xs) {
                Image(systemName: "pawprint.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
                label(name)
            }
        }

        private func tile(_ name: String, _ side: CGFloat, _ radius: CGFloat) -> some View {
            VStack(spacing: AppSpacing.xs) {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(AppColor.tile)
                    .frame(width: side, height: side)
                    .overlay {
                        Image(systemName: "pawprint.fill").foregroundStyle(AppColor.onTile)
                    }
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
