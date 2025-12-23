import Foundation
import MapKit
import Combine
import SwiftUI

@MainActor
class MapViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    // 地圖中心
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 25.0339, longitude: 121.5644),
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )
    
    // 停車場資料
    @Published var parkingLots: [ParkingLot] = []
    
    // MARK: - Private Properties
    private let service = ParkingDataService()
    private let locationManager = LocationManager()
    private var cancellables = Set<AnyCancellable>()
    
    // ★★★ 設定自動搜尋的縮放門檻 ★★★
    // 0.05 代表大概一個行政區的大小，拉得比這個遠就不自動搜，避免效能浪費
    private let autoSearchThreshold: Double = 0.05
    
    // MARK: - Init
    init() {
        // 1. 定位更新邏輯
        locationManager.$userLocation
            .compactMap { $0 }
            .first()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] coordinate in
                self?.moveMapAndSearch(to: coordinate)
            }
            .store(in: &cancellables)
        
        locationManager.requestPermission()
        
        // 2. ★★★ 新增：自動搜尋監聽 (Debounce) ★★★
        // 當 region 改變時，等待 0.8 秒，如果沒有新的移動，就執行搜尋
        $region
            // 使用 debounce 防止滑動過程中瘋狂觸發
            .debounce(for: .seconds(0.8), scheduler: RunLoop.main)
            .sink { [weak self] newRegion in
                self?.checkAndAutoSearch(region: newRegion)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Functions
    
    /// 檢查是否符合自動搜尋條件
    private func checkAndAutoSearch(region: MKCoordinateRegion) {
        // 條件 1: 地圖要拉得夠近 (span 小於門檻)
        guard region.span.latitudeDelta < autoSearchThreshold else {
            print("範圍太大，略過自動搜尋")
            return
        }
        
        // 條件 2: 執行搜尋 (這裡呼叫 searchParking)
        print("地圖靜止，執行自動搜尋...")
        searchParking(in: region)
    }
    
    /// 移動地圖並搜尋
    func moveMapAndSearch(to coordinate: CLLocationCoordinate2D) {
        withAnimation(.easeInOut) {
            self.region = MKCoordinateRegion(
                center: coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            )
        }
        // 注意：這裡不需要手動呼叫 searchParking，
        // 因為 region 改變後，上面的 $region 監聽器會自動在 0.8 秒後觸發搜尋
    }
    
    /// 呼叫 Service 搜尋停車場
    func searchParking(in region: MKCoordinateRegion) {
        Task {
            // 先清空舊資料
            self.parkingLots = []
            
            do {
                let results = try await service.searchParking(in: region)
                self.parkingLots = results
            } catch {
                print("搜尋失敗: \(error.localizedDescription)")
            }
        }
    }
    
    /// 搜尋地點 (例如: 台北車站)
    func searchLocation(text: String) {
        guard !text.isEmpty else { return }
        
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = text
        request.region = region
        
        let search = MKLocalSearch(request: request)
        search.start { [weak self] response, error in
            guard let self = self, let mapItem = response?.mapItems.first else { return }
            
            // 移動地圖 (這會觸發 region 改變 -> 進而觸發自動搜尋)
            self.moveMapAndSearch(to: mapItem.placemark.coordinate)
        }
    }
    
    // MARK: - 縮放功能
    func zoomIn() {
        withAnimation {
            region.span = MKCoordinateSpan(
                latitudeDelta: max(0.001, region.span.latitudeDelta * 0.5),
                longitudeDelta: max(0.001, region.span.longitudeDelta * 0.5)
            )
        }
    }
    
    func zoomOut() {
        withAnimation {
            region.span = MKCoordinateSpan(
                latitudeDelta: min(100, region.span.latitudeDelta * 2.0),
                longitudeDelta: min(100, region.span.longitudeDelta * 2.0)
            )
        }
    }
    
    func loadData() {
        // 預留介面
    }
}
