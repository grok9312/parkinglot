import SwiftUI
import Combine

// 1. 定義支付方式結構 (這段必須要有！)
struct PaymentMethod: Identifiable, Codable {
    var id = UUID()
    var name: String        // 自訂名稱
    var type: String        // CreditCard, LinePay, EasyCard
    var cardNumber: String
    var expiryDate: String
    var isDefault: Bool
}

// 2. 定義停車紀錄結構
struct ParkingRecord: Identifiable, Codable {
    var id = UUID()
    let date: Date
    let parkingLot: String
    let duration: String
    let amount: Int
}

class UserViewModel: ObservableObject {
    // --- 會員資料 (自動存擋) ---
    @AppStorage("userName") var name: String = "王小明"
    @AppStorage("userPhone") var phoneNumber: String = "0912-345-678"
    @AppStorage("userEmail") var email: String = "wang@example.com"
    @AppStorage("userPlate") var licensePlate: String = "ABC-1234"
    
    // --- 停車狀態 (重開機歸零) ---
    @Published var isParking: Bool = false
    @Published var parkingDuration: String = "尚未進場"
    
    // --- 歷史紀錄 (自動存擋) ---
    @Published var history: [ParkingRecord] = [] {
        didSet { saveHistory() }
    }
    
    // --- ✅ 新增：支付方式列表 (這就是 PaymentView 缺少的東西) ---
    @Published var savedMethods: [PaymentMethod] = [] {
        didSet { savePaymentMethods() }
    }
    
    private var entryTime: Date?
    private var timer: AnyCancellable?
    
    init() {
        loadHistory()
        loadPaymentMethods()
        
        // 預設給一筆 Line Pay 方便測試
        if savedMethods.isEmpty {
            savedMethods.append(PaymentMethod(name: "Line Pay", type: "LinePay", cardNumber: "已連結", expiryDate: "", isDefault: true))
        }
    }
    
    // --- 停車邏輯 ---
    func startParking() {
        stopTimer()
        self.entryTime = Date()
        self.isParking = true
        self.parkingDuration = "00:00:00"
        
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.updateDuration() }
    }
    
    func stopParking(amount: Int) {
        // 存入歷史紀錄
        let newRecord = ParkingRecord(date: Date(), parkingLot: "中央公園地下停車場", duration: parkingDuration, amount: amount)
        history.insert(newRecord, at: 0)
        
        self.isParking = false
        stopTimer()
    }
    
    // 兼容舊程式碼
    func stopParking() { stopParking(amount: 0) }
    
    private func updateDuration() {
        guard let start = entryTime, isParking else { return }
        let diff = Date().timeIntervalSince(start)
        let hours = Int(diff) / 3600
        let minutes = (Int(diff) % 3600) / 60
        let seconds = Int(diff) % 60
        parkingDuration = String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
    
    private func stopTimer() { timer?.cancel(); timer = nil }
    
    // --- 存擋邏輯 (PaymentView 需要這些) ---
    func updatePaymentMethod(_ method: PaymentMethod) {
        if let index = savedMethods.firstIndex(where: { $0.id == method.id }) {
            savedMethods[index] = method
        } else {
            savedMethods.append(method)
        }
    }
    
    func deletePaymentMethod(at offsets: IndexSet) {
        savedMethods.remove(atOffsets: offsets)
    }
    
    private func savePaymentMethods() {
        if let encoded = try? JSONEncoder().encode(savedMethods) {
            UserDefaults.standard.set(encoded, forKey: "savedPaymentMethods")
        }
    }
    
    private func loadPaymentMethods() {
        if let data = UserDefaults.standard.data(forKey: "savedPaymentMethods"),
           let decoded = try? JSONDecoder().decode([PaymentMethod].self, from: data) {
            savedMethods = decoded
        }
    }
    
    private func saveHistory() {
        if let encoded = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(encoded, forKey: "parkingHistory")
        }
    }
    
    private func loadHistory() {
        if let data = UserDefaults.standard.data(forKey: "parkingHistory"),
           let decoded = try? JSONDecoder().decode([ParkingRecord].self, from: data) {
            history = decoded
        }
    }
}
