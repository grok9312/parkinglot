import SwiftUI

struct PaymentHistoryView: View {
    @ObservedObject var userVM: UserViewModel
    
    // 日期格式設定器
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM/dd HH:mm" // 例如：2023/12/25 14:30
        return formatter
    }()
    
    var body: some View {
        ZStack {
            // 背景色 (淺灰)
            Color(UIColor.systemGroupedBackground)
                .ignoresSafeArea()
            
            if userVM.history.isEmpty {
                // --- 空狀態 (沒有紀錄時顯示) ---
                VStack(spacing: 20) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    Text("目前沒有付款紀錄")
                        .font(.title3)
                        .foregroundColor(.gray)
                }
            } else {
                // --- 紀錄列表 ---
                List {
                    ForEach(userVM.history) { record in
                        HStack(alignment: .center) {
                            // 左邊：停車場與日期
                            VStack(alignment: .leading, spacing: 6) {
                                Text(record.parkingLot)
                                    .font(.headline)
                                    .foregroundColor(.black)
                                
                                Text(dateFormatter.string(from: record.date))
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                
                                // 顯示停車時長
                                Text("停車時長：\(record.duration)")
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }
                            
                            Spacer()
                            
                            // 右邊：金額
                            Text("NT$ \(record.amount)")
                                .font(.title3)
                                .bold()
                                .foregroundColor(.red) // 金額用紅色強調
                        }
                        .padding(.vertical, 8)
                    }
                    // 刪除功能 (左滑刪除)
                    .onDelete(perform: deleteRecord)
                }
                .listStyle(InsetGroupedListStyle()) // iOS 設定頁風格
            }
        }
        .navigationTitle("付款紀錄")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // 刪除紀錄的邏輯
    func deleteRecord(at offsets: IndexSet) {
        userVM.history.remove(atOffsets: offsets)
    }
}

struct PaymentHistoryView_Previews: PreviewProvider {
    static var previews: some View {
        // 塞兩筆假資料來預覽
        let vm = UserViewModel()
        vm.history = [
            ParkingRecord(date: Date(), parkingLot: "中央公園地下停車場", duration: "01:30:00", amount: 60),
            ParkingRecord(date: Date().addingTimeInterval(-86400), parkingLot: "逢甲停車場", duration: "02:15:00", amount: 100)
        ]
        return NavigationView {
            PaymentHistoryView(userVM: vm)
        }
    }
}
