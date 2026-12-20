import MapKit
import SwiftUI
import UIKit

/// MKMapView sarmalayıcısı. MKMapView kullanılır çünkü çizim/yükleme olaylarını (delegate) verir;
/// soğuk açılış ve bağlantı kesilip gelince toparlanma ancak bu olaylarla ölçülebilir.
struct TestMapView: UIViewRepresentable {
    let monitor: TestMonitor
    var showMembers: Bool
    var showZones: Bool
    var bottomInset: CGFloat
    var stressToken: Int

    func makeCoordinator() -> Coordinator {
        Coordinator(monitor: monitor)
    }

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView(frame: .zero)
        map.delegate = context.coordinator
        map.showsUserLocation = false
        map.register(MKMarkerAnnotationView.self, forAnnotationViewWithReuseIdentifier: Coordinator.memberReuseID)
        map.setRegion(
            MKCoordinateRegion(center: SampleData.center, latitudinalMeters: 6000, longitudinalMeters: 6000),
            animated: false
        )
        context.coordinator.map = map
        context.coordinator.lastStressToken = stressToken
        monitor.add("MKMapView oluşturuldu")
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        let coordinator = context.coordinator
        coordinator.apply(showMembers: showMembers, showZones: showZones)

        if map.layoutMargins.bottom != bottomInset {
            map.layoutMargins = UIEdgeInsets(top: 0, left: 0, bottom: bottomInset, right: 0)
        }

        if stressToken != coordinator.lastStressToken {
            coordinator.lastStressToken = stressToken
            DispatchQueue.main.async { coordinator.runStress() }
        }
    }

    final class Coordinator: NSObject, MKMapViewDelegate {
        static let memberReuseID = "member"

        let monitor: TestMonitor
        weak var map: MKMapView?
        var lastStressToken = 0

        private var membersShown = false
        private var zonesShown = false
        private var isLoading = false
        private var lastFullyRendered: Bool?
        private var stressRunning = false

        private let memberAnnotations: [MemberAnnotation] = SampleData.members.map { MemberAnnotation(member: $0) }
        private let zoneOverlays: [MKCircle] = SampleData.zones.map { zone in
            let circle = MKCircle(center: zone.center, radius: zone.radius)
            circle.title = zone.name
            return circle
        }

        init(monitor: TestMonitor) {
            self.monitor = monitor
            super.init()
        }

        // MARK: Katmanlar

        func apply(showMembers: Bool, showZones: Bool) {
            guard let map else { return }
            if showMembers != membersShown {
                membersShown = showMembers
                if showMembers {
                    map.addAnnotations(memberAnnotations)
                } else {
                    map.removeAnnotations(memberAnnotations)
                }
                monitor.add(showMembers ? "10 üye işareti eklendi" : "Üye işaretleri kaldırıldı")
            }
            if showZones != zonesShown {
                zonesShown = showZones
                if showZones {
                    map.addOverlays(zoneOverlays, level: .aboveRoads)
                } else {
                    map.removeOverlays(zoneOverlays)
                }
                monitor.add(showZones ? "20 güvenli bölge eklendi" : "Güvenli bölgeler kaldırıldı")
            }
        }

        // MARK: Stres testi (otomatik yakınlaştırma, kaydırma, döndürme)

        func runStress() {
            guard let map, !stressRunning else { return }
            stressRunning = true
            let markerCount = membersShown ? memberAnnotations.count : 0
            let zoneCount = zonesShown ? zoneOverlays.count : 0
            let center = SampleData.center

            func camera(_ coordinate: CLLocationCoordinate2D,
                        _ distance: CLLocationDistance,
                        heading: CLLocationDirection = 0,
                        pitch: CGFloat = 0) -> MKMapCamera {
                MKMapCamera(lookingAtCenter: coordinate, fromDistance: distance, pitch: pitch, heading: heading)
            }

            var steps: [MKMapCamera] = []
            steps.append(camera(center, 25000))
            steps.append(camera(center, 3000))
            for member in SampleData.members.prefix(5) {
                steps.append(camera(member.coordinate, 1200))
            }
            steps.append(camera(center, 700, heading: 90, pitch: 45))
            steps.append(camera(center, 700, heading: 220, pitch: 45))
            steps.append(camera(SampleData.members[7].coordinate, 400))
            steps.append(camera(center, 15000))
            steps.append(camera(center, 2000))
            steps.append(camera(center, 8000))

            monitor.beginStress()
            let stepDuration = 1.4
            for (index, step) in steps.enumerated() {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * stepDuration) { [weak map] in
                    map?.setCamera(step, animated: true)
                }
            }
            let total = Double(steps.count) * stepDuration + 0.6
            DispatchQueue.main.asyncAfter(deadline: .now() + total) { [weak self] in
                guard let self else { return }
                self.stressRunning = false
                self.monitor.endStress(markers: markerCount, zones: zoneCount)
            }
        }

        // MARK: MKMapViewDelegate — çizim ve yükleme olayları

        func mapViewWillStartRenderingMap(_ mapView: MKMapView) {
            monitor.markRenderStart()
        }

        func mapViewDidFinishRenderingMap(_ mapView: MKMapView, fullyRendered: Bool) {
            if fullyRendered {
                monitor.markFullRender()
            }
            if lastFullyRendered != fullyRendered {
                monitor.add(fullyRendered ? "Çizim: tamamlandı (tam)" : "Çizim: EKSİK (bazı karolar yüklenemedi)")
                lastFullyRendered = fullyRendered
            }
        }

        func mapViewWillStartLoadingMap(_ mapView: MKMapView) {
            if !isLoading {
                isLoading = true
                monitor.add("Harita verisi yükleniyor…")
            }
        }

        func mapViewDidFinishLoadingMap(_ mapView: MKMapView) {
            if isLoading {
                isLoading = false
                monitor.add("Harita verisi yüklendi")
            }
        }

        func mapViewDidFailLoadingMap(_ mapView: MKMapView, withError error: Error) {
            isLoading = false
            monitor.add("HARİTA YÜKLENEMEDİ: \(error.localizedDescription)")
        }

        // MARK: Görünümler

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard let memberAnnotation = annotation as? MemberAnnotation else { return nil }
            let view = mapView.dequeueReusableAnnotationView(withIdentifier: Self.memberReuseID, for: memberAnnotation)
            guard let marker = view as? MKMarkerAnnotationView else { return view }
            marker.annotation = memberAnnotation
            marker.markerTintColor = memberAnnotation.member.color
            marker.glyphText = "\(memberAnnotation.member.id + 1)"
            marker.displayPriority = .required
            marker.canShowCallout = true
            return marker
        }

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let circle = overlay as? MKCircle {
                let renderer = MKCircleRenderer(circle: circle)
                renderer.fillColor = UIColor.systemGreen.withAlphaComponent(0.15)
                renderer.strokeColor = UIColor.systemGreen.withAlphaComponent(0.8)
                renderer.lineWidth = 1.5
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }
    }
}
