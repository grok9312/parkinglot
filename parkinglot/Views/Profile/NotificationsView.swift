import SwiftUI

struct NotificationsView: View {
    // 假資料 (模擬從後端抓到的通知)
    let notifications = [
        "你有一筆待繳費",
        "行銷活動：打8折",
        "系統維護通知：明日凌晨 02:00",
        "新停車場上線囉！"
    ]
    
    var body: some View {
        ZStack {
            // 背景色：淺灰
            Color(UIColor.systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // 標題 (依照線稿在左上角)
                    Text("通知")
                        .font(.largeTitle)
                        .bold()
                        .padding(.top, 20)
                        .padding(.horizontal, 20)
                    
                    // 通知列表區塊 (白底圓角)
                    VStack(spacing: 0) {
                        ForEach(notifications, id: \.self) { note in
                            VStack(spacing: 0) {
                                HStack(spacing: 20) {
                                    // 鈴鐺圖示
                                    Image(systemName: "bell.fill")
                                        .font(.title2)
                                        .foregroundColor(.gray)
                                    
                                    // 通知文字
                                    Text(note)
                                        .font(.system(size: 18))
                                        .foregroundColor(.black)
                                    
                                    Spacer()
                                }
                                .padding(.vertical, 20)
                                .padding(.horizontal, 20)
                                
                                // 分隔線 (除了最後一項之外都顯示)
                                if note != notifications.last {
                                    Divider()
                                        .padding(.leading, 60) // 讓線往內縮一點，避開圖示
                                }
                            }
                        }
                    }
                    .background(Color.white)
                    .cornerRadius(12)
                    .padding(.horizontal, 20)
                }
            }
        }
        // 設定導覽列樣式
        .navigationBarTitleDisplayMode(.inline)
    }
}

// 預覽
struct NotificationsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            NotificationsView()
        }
    }
}
