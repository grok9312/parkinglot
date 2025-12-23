import Foundation
import MapKit

class ParkingDataService {
    
    /// 在指定的區域搜尋「停車場」
    /// - Parameter region: 要搜尋的地圖範圍
    /// - Returns: 停車場陣列
    func searchParking(in region: MKCoordinateRegion) async throws -> [ParkingLot] {
        
        // 1. 設定搜尋請求
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = "停車場" // 搜尋關鍵字
        request.region = region
        
        // 2. 執行搜尋
        let search = MKLocalSearch(request: request)
        let response = try await search.start()
        
        // 3. 將搜尋結果 (MKMapItem) 轉換成我們的 ParkingLot 模型
        let parkingLots = response.mapItems.compactMap { item -> ParkingLot? in
            
            // 先把座標抓出來，比較好寫
            let coordinate = item.placemark.coordinate
            
            return ParkingLot(
                // 1. ID: 隨機產生
                id: UUID().uuidString,
                
                // 2. 名稱: 如果沒有就顯示未知
                name: item.name ?? "未知停車場",
                
                // 3. 地址: Apple Maps 的地址通常藏在 title 或 subtitle
                address: item.placemark.title ?? "未知地址",
                
                // 4. 總車位: API 沒給，先填 0
                totalSpaces: 0,
                
                // 5. 剩餘車位: API 沒給，先填 0 (HomeMapView 已設定為 0 就不顯示)
                availableSpaces: 0,
                
                // 6. 緯度 (拆開存)
                latitude: coordinate.latitude,
                
                // 7. 經度 (拆開存)
                longitude: coordinate.longitude
            )
        }
        
        return parkingLots
    }
}
