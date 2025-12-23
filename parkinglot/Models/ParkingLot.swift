import Foundation
import CoreLocation

struct ParkingLot: Identifiable, Codable {
    let id: String
    let name: String
    let address: String
    let totalSpaces: Int
    let availableSpaces: Int // 動態剩餘車位
    let latitude: Double
    let longitude: Double
    
    // 方便 MapKit 使用的座標屬性
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
