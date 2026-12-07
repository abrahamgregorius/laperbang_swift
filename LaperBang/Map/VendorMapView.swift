import MapKit
import SwiftUI

// MARK: - Config

/// Declarative configuration for the reusable MapKit wrapper used on every map screen.
struct MapConfig {
    var vendors: [Vendor] = []
    /// Vendor to draw the blue route polyline from (to the user pin).
    var routeToVendor: Vendor?
    /// Draws the blue service-radius circle around the user.
    var showRadius: Bool = false
    var interactive: Bool = true
    /// Called when the user taps a vendor annotation.
    var onTapVendor: ((Vendor) -> Void)?

    static func discovery(vendors: [Vendor], onTapVendor: ((Vendor) -> Void)? = nil) -> MapConfig {
        MapConfig(vendors: vendors, routeToVendor: nil, showRadius: true, interactive: true, onTapVendor: onTapVendor)
    }

    static func navigation(vendor: Vendor) -> MapConfig {
        MapConfig(vendors: [vendor], routeToVendor: vendor, showRadius: false, interactive: true, onTapVendor: nil)
    }
}

// MARK: - Representable

struct VendorMapView: UIViewRepresentable {
    let config: MapConfig
    var userCoordinate: CLLocationCoordinate2D = MockData.userCoordinate

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.showsUserLocation = false
        map.delegate = context.coordinator
        map.isScrollEnabled = config.interactive
        map.isZoomEnabled = config.interactive
        map.isRotateEnabled = false
        map.isPitchEnabled = false
        map.preferredConfiguration = MKStandardConfiguration(elevationStyle: .flat)
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.apply(config: config, userCoordinate: userCoordinate, to: map)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, MKMapViewDelegate {
        var parent: VendorMapView
        private var lastConfigKey: String = ""

        init(_ parent: VendorMapView) {
            self.parent = parent
        }

        func apply(config: MapConfig, userCoordinate: CLLocationCoordinate2D, to map: MKMapView) {
            let key = configKey(config, userCoordinate: userCoordinate)
            guard key != lastConfigKey else { return }
            lastConfigKey = key

            map.removeOverlays(map.overlays)
            map.removeAnnotations(map.annotations)

            map.addAnnotation(UserAnnotation(coordinate: userCoordinate))

            for vendor in config.vendors {
                map.addAnnotation(VendorAnnotation(vendor: vendor))
            }

            if config.showRadius {
                let circle = MKCircle(center: userCoordinate, radius: 260)
                map.addOverlay(circle)
            }

            if let vendor = config.routeToVendor {
                map.addOverlay(MKPolyline(coordinates: Self.routeCoordinates(from: vendor.coordinate, to: userCoordinate), count: 4))
            }

            map.setRegion(Self.region(for: config.vendors, user: userCoordinate, route: config.routeToVendor != nil), animated: false)
        }

        private func configKey(_ config: MapConfig, userCoordinate: CLLocationCoordinate2D) -> String {
            "\(config.vendors.map(\.id).joined(separator: ","))|\(config.routeToVendor?.id ?? "-")|\(config.showRadius)|\(userCoordinate.latitude),\(userCoordinate.longitude)"
        }

        static func region(for vendors: [Vendor], user: CLLocationCoordinate2D, route: Bool) -> MKCoordinateRegion {
            var points: [CLLocationCoordinate2D] = [user] + vendors.map(\.coordinate)
            if route, let vendor = vendors.first {
                points += routeCoordinates(from: vendor.coordinate, to: user)
            }
            let lats = points.map(\.latitude)
            let lons = points.map(\.longitude)
            let spanLat = max((lats.max() ?? 0) - (lats.min() ?? 0), 0.008) * 2.4
            let spanLon = max((lons.max() ?? 0) - (lons.min() ?? 0), 0.008) * 2.4
            let center = CLLocationCoordinate2D(
                latitude: ((lats.max() ?? 0) + (lats.min() ?? 0)) / 2,
                longitude: ((lons.max() ?? 0) + (lons.min() ?? 0)) / 2
            )
            return MKCoordinateRegion(center: center, span: MKCoordinateSpan(latitudeDelta: spanLat, longitudeDelta: spanLon))
        }

        /// L-shaped street-style route between two points.
        static func routeCoordinates(from vendor: CLLocationCoordinate2D, to user: CLLocationCoordinate2D) -> [CLLocationCoordinate2D] {
            let midLon = (vendor.longitude + user.longitude) / 2
            return [
                vendor,
                CLLocationCoordinate2D(latitude: vendor.latitude, longitude: midLon),
                CLLocationCoordinate2D(latitude: user.latitude, longitude: midLon),
                user
            ]
        }

        // MARK: MKMapViewDelegate

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if let vendorAnnotation = annotation as? VendorAnnotation {
                let identifier = "vendor-pin"
                let view = (mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKAnnotationView)
                    ?? MKAnnotationView(annotation: vendorAnnotation, reuseIdentifier: identifier)
                view.annotation = vendorAnnotation
                view.image = Self.pinImage(for: vendorAnnotation.vendor.pin)
                view.canShowCallout = false
                view.displayPriority = .defaultHigh
                return view
            }
            if annotation is UserAnnotation {
                let identifier = "user-pin"
                let view = (mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKAnnotationView)
                    ?? MKAnnotationView(annotation: annotation, reuseIdentifier: identifier)
                view.annotation = annotation
                view.image = Self.userPinImage()
                view.displayPriority = .required
                return view
            }
            return nil
        }

        func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
            if let vendorAnnotation = view.annotation as? VendorAnnotation {
                mapView.deselectAnnotation(vendorAnnotation, animated: false)
                parent.config.onTapVendor?(vendorAnnotation.vendor)
            }
        }

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let circle = overlay as? MKCircle {
                let renderer = MKCircleRenderer(circle: circle)
                renderer.fillColor = UIColor(Theme.primary).withAlphaComponent(0.14)
                renderer.strokeColor = UIColor(Theme.primary).withAlphaComponent(0.35)
                renderer.lineWidth = 1.5
                return renderer
            }
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = UIColor(Theme.primary)
                renderer.lineWidth = 4
                renderer.lineJoin = .round
                renderer.lineCap = .round
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        // MARK: Pin rendering

        static func pinImage(for category: PinCategory) -> UIImage? {
            let symbol: String
            let tint: UIColor
            switch category {
            case .makanan:
                symbol = "fork.knife"
                tint = UIColor(Theme.danger)
            case .minuman:
                symbol = "cup.and.saucer.fill"
                tint = UIColor(Theme.tileAmber)
            case .lokasimu:
                symbol = "location.fill"
                tint = UIColor(Theme.primary)
            }
            return circlePinImage(size: 36, symbolName: symbol, tint: tint)
        }

        static func userPinImage() -> UIImage? {
            circlePinImage(size: 40, symbolName: "location.fill", tint: UIColor(Theme.primary), ringColor: .white)
        }

        private static func circlePinImage(size: CGFloat, symbolName: String, tint: UIColor, ringColor: UIColor? = nil) -> UIImage? {
            let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
            return renderer.image { _ in
                let rect = CGRect(x: 0, y: 0, width: size, height: size)
                let circlePath = UIBezierPath(ovalIn: rect.insetBy(dx: 3, dy: 3))
                UIColor.white.setFill()
                circlePath.fill()
                if let ringColor {
                    ringColor.setStroke()
                    circlePath.lineWidth = 3
                    circlePath.stroke()
                }

                let config = UIImage.SymbolConfiguration(pointSize: size * 0.42, weight: .semibold)
                if let symbol = UIImage(systemName: symbolName, withConfiguration: config)?
                    .withTintColor(tint, renderingMode: .alwaysOriginal) {
                    let symbolSize = symbol.size
                    let origin = CGPoint(x: (size - symbolSize.width) / 2, y: (size - symbolSize.height) / 2)
                    symbol.draw(at: origin)
                }
            }
        }
    }
}

// MARK: - Annotations

final class VendorAnnotation: NSObject, MKAnnotation {
    let vendor: Vendor
    var coordinate: CLLocationCoordinate2D { vendor.coordinate }
    var title: String? { vendor.name }

    init(vendor: Vendor) {
        self.vendor = vendor
    }
}

final class UserAnnotation: NSObject, MKAnnotation {
    let coordinate: CLLocationCoordinate2D

    init(coordinate: CLLocationCoordinate2D) {
        self.coordinate = coordinate
    }
}
