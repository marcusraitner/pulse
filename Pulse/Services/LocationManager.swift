//
//  LocationManager.swift
//  Pulse
//
//  Created by Marcus Raitner on 10.03.26.
//

import Foundation
import MapKit
import CoreLocation
import OSLog

/// Wraps CoreLocation permission requests and one-shot coordinate capture.
/// Once a location fix is obtained it is automatically reverse-geocoded via `MKReverseGeocodingRequest`.
/// Consumers react to new locations by assigning a closure to `setItem`.
@Observable
class LocationManager: NSObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    private let logger = Logger(subsystem: "de.raitner.pulse", category: "LocationManager")

    /// Called with the first `MKMapItem` whenever reverse geocoding produces a result.
    var setItem: (MKMapItem) -> Void = { _ in }

    /// The most recently obtained device location.
    var location: CLLocation?

    /// Reverse-geocoded map items for the current location.
    /// Setting this property automatically calls `setItem` with the first result.
    var mapItems: [MKMapItem] = [] {
        didSet {
            if let item = mapItems.first { setItem(item) }
        }
    }

    /// The current CoreLocation authorisation status.
    var authorizationStatus: CLAuthorizationStatus

    /// `true` from `requestLocation()` until the fix is geocoded, fails or is cancelled.
    private(set) var isLocating = false

    override init() {
        self.authorizationStatus = locationManager.authorizationStatus
        super.init()
        locationManager.delegate = self
    }
    
    /// Requests the user's location, prompting for authorisation if not yet determined.
    /// If permission is already granted, a one-shot location fix is requested immediately.
    func requestLocation() {
        switch locationManager.authorizationStatus {
        case .notDetermined:
            isLocating = true
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            isLocating = true
            locationManager.requestLocation()
        default:
            break
        }
    }

    /// Cancels a pending one-shot request, e.g. once the user picked a location by hand.
    func cancelLocationRequest() {
        locationManager.stopUpdatingLocation()
        isLocating = false
    }

    /// Reverse-geocodes `coordinate` into a single-line address, or `nil` if none is found.
    func address(for coordinate: CLLocationCoordinate2D) async -> String? {
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        guard let request = MKReverseGeocodingRequest(location: location) else { return nil }
        do {
            let items = try await request.mapItems
            return items.first?.addressRepresentations?.fullAddress(includingRegion: false, singleLine: true)
        } catch {
            logger.error("Error reverse geocoding coordinate: \(error.localizedDescription)")
            return nil
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        self.authorizationStatus = manager.authorizationStatus
        switch locationManager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            // This callback also fires when the manager is created. Only continue a request
            // the user started (e.g. one waiting for the permission prompt), so GPS never
            // runs just because a moment was opened.
            if isLocating {
                locationManager.requestLocation()
            }
        case .notDetermined:
            // still waiting for the user's answer to the permission prompt
            break
        default:
            // permission denied or restricted: no fix will come
            isLocating = false
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        location = locations.first

        guard let location = location else { return }

        Task { [weak self] in
            guard let self else { return }
            defer { isLocating = false }
            do {
                guard let request = MKReverseGeocodingRequest(location: location) else { return }
                let items = try await request.mapItems
                await MainActor.run { self.mapItems = items }
            } catch {
                logger.error("Error reverse geocoding location: \(error.localizedDescription)")
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        isLocating = false
        logger.error("\(error.localizedDescription)")
    }
}

