import Foundation
import CoreLocation
import Combine  // <--- 關鍵！加上這行，紅字就會全部消失

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    
    // 發布使用者的位置，讓 ViewModel 可以監聽
    @Published var userLocation: CLLocationCoordinate2D?
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest // 設定為最高精準度
    }
    
    func requestPermission() {
        // 請求授權 (只在使用期間)
        manager.requestWhenInUseAuthorization()
        // 開始更新位置
        manager.startUpdatingLocation()
    }
    
    // 系統回報位置時會觸發這裡
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        self.userLocation = location.coordinate
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("定位失敗: \(error.localizedDescription)")
    }
}
