import CoreLocation
import MapKit
import UIKit

/// Yapay aile üyesi. Gerçek bir kişiye ait değildir.
struct SyntheticMember {
    let id: Int
    let name: String
    let coordinate: CLLocationCoordinate2D
    let color: UIColor
}

/// Yapay güvenli bölge. Gerçek bir eve, okula veya adrese ait değildir.
struct SyntheticZone {
    let id: Int
    let name: String
    let center: CLLocationCoordinate2D
    let radius: CLLocationDistance
}

enum SampleData {
    /// Yapay merkez noktası (kamuya açık bir şehir merkezi; kimsenin konumu değildir).
    static let center = CLLocationCoordinate2D(latitude: 41.0150, longitude: 28.9790)

    static func offset(_ dLat: Double, _ dLon: Double) -> CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: center.latitude + dLat, longitude: center.longitude + dLon)
    }

    static let palette: [UIColor] = [
        .systemRed, .systemBlue, .systemGreen, .systemOrange, .systemPurple,
        .systemTeal, .systemPink, .systemIndigo, .systemBrown, .systemYellow
    ]

    /// 10 yapay üye (ürün direktörünün istediği yük).
    static let members: [SyntheticMember] = (0..<10).map { index in
        let angle = Double(index) / 10.0 * 2.0 * Double.pi
        let distance = 0.010 + 0.004 * Double(index % 3)
        let coordinate = offset(distance * sin(angle), distance * 1.3 * cos(angle))
        return SyntheticMember(id: index, name: "Test üyesi \(index + 1)", coordinate: coordinate, color: palette[index])
    }

    /// 20 yapay güvenli bölge, yarıçap 100–500 m (ürün direktörünün istediği yük).
    static let zones: [SyntheticZone] = (0..<20).map { index in
        let angle = Double(index) / 20.0 * 2.0 * Double.pi + 0.3
        let distance = 0.006 + 0.012 * Double(index % 4) / 3.0
        let radius = 100.0 + Double((index * 37) % 9) * 50.0
        let center = offset(distance * sin(angle), distance * 1.3 * cos(angle))
        return SyntheticZone(id: index, name: "Test bölgesi \(index + 1)", center: center, radius: radius)
    }
}

/// Harita işareti için yapay üye sarmalayıcısı.
final class MemberAnnotation: NSObject, MKAnnotation {
    let member: SyntheticMember

    init(member: SyntheticMember) {
        self.member = member
        super.init()
    }

    var coordinate: CLLocationCoordinate2D { member.coordinate }
    var title: String? { member.name }
}
