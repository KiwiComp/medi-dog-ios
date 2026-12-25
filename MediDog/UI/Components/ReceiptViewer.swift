//
//  ReceiptViewer.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-25.
//

import SwiftUI
import UIKit

/// A receipt in full screen, which can be made larger with the buttons or by pinching. Show it with
/// `fullScreenCover`. It is always dark, since that makes the receipt easiest to see.
struct ReceiptViewer: View {
    let photo: Data
    let onClose: () -> Void

    @State private var image: UIImage?
    @State private var zoom = ReceiptZoom()

    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            header
            ZStack {
                if let image {
                    ZoomableImage(
                        image: image,
                        label: String(localized: "receipt_viewer.photo"),
                        zoom: $zoom
                    )
                } else {
                    ProgressView()
                        .tint(AppColor.text)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            zoomButtons
        }
        .padding(.bottom, AppSpacing.xxl)
        .ignoresSafeArea(.container, edges: .bottom)
        .background(AppColor.background, ignoresSafeAreaEdges: .all)
        .preferredColorScheme(.dark)
        .task(id: photo) { image = await UIImage.decoded(photo) }
    }

    private var header: some View {
        HStack(spacing: AppSpacing.lg) {
            Text(String(localized: "receipt_viewer.title"))
                .appFont(.title)
                .foregroundStyle(AppColor.text)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            IconButton(
                icon: .close,
                label: String(localized: "receipt_viewer.close"),
                action: onClose
            )
        }
        .padding(.horizontal, AppSpacing.xl)
    }

    private var zoomButtons: some View {
        HStack(spacing: AppSpacing.lg) {
            zoomButton(
                .minus, label: String(localized: "receipt_viewer.zoom_out"), step: zoom.previous)
            Text(zoom.text)
                .appFont(.body, weight: .medium)
                .foregroundStyle(AppColor.text)
                // The buttons do not move when the number of digits changes.
                .frame(minWidth: AppWidth.md)
            zoomButton(.plus, label: String(localized: "receipt_viewer.zoom_in"), step: zoom.next)
        }
        .padding(.horizontal, AppSpacing.xl)
    }

    private func zoomButton(_ icon: AppIcon, label: String, step: Double?) -> some View {
        IconButton(icon: icon, label: label) {
            guard let step else { return }
            zoom.scale = step
            AccessibilityNotification.Announcement(zoom.text).post()
        }
        .disabled(step == nil)
    }
}

/// How much larger the receipt is than when it is as wide as the screen.
struct ReceiptZoom: Equatable {
    /// What the buttons go between. Pinching also stops at the first and the last one.
    static let steps = [1, 1.5, 2, 3]

    var scale = 1.0

    /// `nil` at the last step.
    var next: Double? { Self.steps.first { Self.percent($0) > Self.percent(scale) } }
    /// `nil` at the first step.
    var previous: Double? { Self.steps.last { Self.percent($0) < Self.percent(scale) } }

    /// Such as "150 %".
    var text: String { scale.formatted(.percent.precision(.fractionLength(0))) }

    /// Pinching almost never stops exactly at a step. Whole percents, as in the text, make sure that
    /// the user sees a change after every tap.
    private static func percent(_ scale: Double) -> Int { Int((scale * 100).rounded()) }
}

/// SwiftUI has no scroll view that zooms.
private struct ZoomableImage: UIViewRepresentable {
    let image: UIImage
    let label: String
    @Binding var zoom: ReceiptZoom

    func makeUIView(context: Context) -> ZoomingScrollView {
        let view = ZoomingScrollView(image: image, label: label)
        view.onPinch = { zoom.scale = $0 }
        return view
    }

    func updateUIView(_ view: ZoomingScrollView, context: Context) {
        view.onPinch = { zoom.scale = $0 }
        view.zoom(to: zoom.scale)
    }
}

private final class ZoomingScrollView: UIScrollView, UIScrollViewDelegate {
    /// Gets the new scale while the user pinches.
    var onPinch: (Double) -> Void = { _ in }

    private let imageView: UIImageView
    private var layoutWidth: CGFloat = 0

    init(image: UIImage, label: String) {
        imageView = UIImageView(image: image)
        super.init(frame: .zero)
        addSubview(imageView)
        imageView.isAccessibilityElement = true
        imageView.accessibilityLabel = label
        imageView.accessibilityTraits = .image
        delegate = self
        minimumZoomScale = ReceiptZoom.steps.first ?? 1
        maximumZoomScale = ReceiptZoom.steps.last ?? 1
        bouncesZoom = false
        contentInsetAdjustmentBehavior = .never
        showsHorizontalScrollIndicator = false
        showsVerticalScrollIndicator = false
        pinchGestureRecognizer?.addTarget(self, action: #selector(pinch))
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func zoom(to scale: Double) {
        let isPinching = [.began, .changed].contains(pinchGestureRecognizer?.state)
        guard scale != zoomScale, !isPinching else { return }
        setZoomScale(scale, animated: true)
    }

    @objc private func pinch() { onPinch(zoomScale) }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0, bounds.width != layoutWidth, let image = imageView.image else {
            return
        }
        layoutWidth = bounds.width
        let width = bounds.width - 2 * AppSpacing.xl
        let size = CGSize(width: width, height: width * image.size.height / image.size.width)
        imageView.frame = CGRect(origin: .zero, size: size)
        contentSize = size
        centerImage()
        contentOffset = CGPoint(x: -contentInset.left, y: -contentInset.top)
    }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? { imageView }

    func scrollViewDidZoom(_ scrollView: UIScrollView) { centerImage() }

    /// The margins of the screen, or more when the image does not fill it.
    private func centerImage() {
        let x = max(AppSpacing.xl, (bounds.width - contentSize.width) / 2)
        let y = max(0, (bounds.height - contentSize.height) / 2)
        contentInset = UIEdgeInsets(top: y, left: x, bottom: y, right: x)
    }
}

#if DEBUG
    #Preview("Always dark") {
        ReceiptViewer(photo: .exampleReceipt) {}
    }

    #Preview("Large text") {
        ReceiptViewer(photo: .exampleReceipt) {}
            .dynamicTypeSize(.accessibility3)
    }
#endif
