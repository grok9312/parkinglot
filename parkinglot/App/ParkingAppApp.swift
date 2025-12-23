import SwiftUI

@main
struct ParkingAppApp: App {
    var body: some Scene {
        WindowGroup {
            // 這裡指定 App 開啟後的第一個畫面
            HomeMapView()
        }
    }
}
