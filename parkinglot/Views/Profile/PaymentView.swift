import SwiftUI

struct PaymentView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var userVM: UserViewModel
    
    // false = 首頁進來 (付錢)
    // true  = 選單進來 (設定資料)
    var isFromMenu: Bool = false
    
    // --- 模擬付款用的狀態變數 ---
    @State private var isProcessing = false
    @State private var showSuccess = false
    @State private var finalFee: Int = 0
    
    // 定義品牌黃色
    let brandYellow = Color(red: 253/255, green: 209/255, blue: 0/255)
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 背景
                if isFromMenu {
                    Color(UIColor.systemGroupedBackground).ignoresSafeArea()
                } else {
                    brandYellow.ignoresSafeArea()
                }
                
                // 內容
                if isFromMenu {
                    settingsInterface
                } else {
                    paymentInterface
                }
                
                // 遮罩
                if isProcessing { loadingOverlay }
                if showSuccess { successOverlay }
            }
            .navigationBarHidden(true)
        }
    }
    
    // MARK: - A. 管理介面
    var settingsInterface: some View {
        VStack(spacing: 0) {
            // 自訂導覽列
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.black)
                        .frame(width: 40, height: 40)
                        .background(Color.white)
                        .clipShape(Circle())
                        .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 1)
                }
                Spacer()
                Text("支付管理").font(.system(size: 18, weight: .bold)).padding(.trailing, 40)
                Spacer()
            }
            .padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 10)
            
            ScrollView {
                VStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("付款方式管理").font(.system(size: 14)).foregroundColor(.gray).padding(.leading, 8)
                        
                        VStack(spacing: 0) {
                            // 讀取 ViewModel 資料
                            ForEach(userVM.savedMethods) { method in
                                // 點擊可編輯
                                NavigationLink(destination: EditPaymentMethodView(userVM: userVM, editingMethod: method)) {
                                    PaymentRowItem(
                                        iconName: methodIcon(for: method.type),
                                        iconColor: .blue,
                                        title: method.name,
                                        statusText: methodStatus(for: method),
                                        statusColor: .gray,
                                        isImage: method.type != "CreditCard"
                                    )
                                }
                                Divider().padding(.leading, 56)
                            }
                            .onDelete(perform: userVM.deletePaymentMethod)
                            
                            // 新增按鈕
                            NavigationLink(destination: EditPaymentMethodView(userVM: userVM, editingMethod: nil)) {
                                HStack(spacing: 16) {
                                    Image(systemName: "plus.circle.fill").resizable().frame(width: 24, height: 24).foregroundColor(.blue).padding(.leading, 4)
                                    Text("新增支付方式").font(.system(size: 16)).foregroundColor(.blue)
                                    Spacer()
                                }
                                .padding(16)
                            }
                        }
                        .background(Color.white).cornerRadius(16)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("紀錄與設定").font(.system(size: 14)).foregroundColor(.gray).padding(.leading, 8)
                        
                        // ✅ 修改重點：只保留「付款紀錄查詢」，移除了發票設定
                        VStack(spacing: 0) {
                            NavigationLink(destination: PaymentHistoryView(userVM: userVM)) {
                                SettingRowItem(iconName: "clock.arrow.circlepath", iconColor: .blue, title: "付款紀錄查詢")
                            }
                        }
                        .background(Color.white).cornerRadius(16)
                    }
                }
                .padding(.horizontal, 16).padding(.top, 10)
            }
        }
    }
    
    // MARK: - 輔助函數
    func methodIcon(for type: String) -> String {
        switch type {
        case "LinePay": return "linepay-logo"
        case "EasyCard": return "easycard-logo"
        default: return "creditcard.fill"
        }
    }
    
    func methodStatus(for method: PaymentMethod) -> String {
        if method.type == "CreditCard" {
            return "Visa **** \(method.cardNumber.suffix(4))"
        }
        return "已綁定"
    }
    
    // MARK: - B. 支付介面
    var paymentInterface: some View {
        ScrollView {
            VStack(spacing: 30) {
                VStack(spacing: 8) {
                    Text("選擇支付方式").font(.title2).bold()
                    Text("請選擇您偏好的付款管道").font(.caption).foregroundColor(.black.opacity(0.6))
                }
                .padding(.top, 40)
                
                HStack(spacing: 20) {
                    PaymentCardButton(imageName: "linepay-logo", color: .green) { startPayment() }
                    PaymentCardButton(imageName: "easycard-logo", color: .blue) { startPayment() }
                }
                .padding(.horizontal, 20)
                
                Button(action: { startPayment() }) {
                    HStack(spacing: 20) {
                        Image(systemName: "creditcard.fill").font(.largeTitle).foregroundColor(.gray).frame(width: 50, height: 50)
                        Text("信用卡 / 金融卡").font(.title3).bold().foregroundColor(.black)
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(.gray)
                    }
                    .padding().frame(height: 100).background(Color.white).cornerRadius(16).shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
        }
    }
    
    // MARK: - 動畫元件
    var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea()
            VStack(spacing: 15) {
                ProgressView().scaleEffect(1.5).tint(.white)
                Text("付款處理中...").foregroundColor(.white).font(.headline)
            }
            .padding(30).background(Color.black.opacity(0.7)).cornerRadius(16)
        }
        .zIndex(2)
    }
    
    var successOverlay: some View {
        ZStack {
            Color.black.opacity(0.2).ignoresSafeArea()
            VStack(spacing: 20) {
                Image(systemName: "checkmark.circle.fill").font(.system(size: 80)).foregroundColor(Color.green).padding(.top, 10)
                Text("付款成功！").font(.title).bold()
                Divider()
                VStack(spacing: 10) {
                    HStack { Text("停車時間").foregroundColor(.gray); Spacer(); Text(userVM.isParking ? userVM.parkingDuration : "01:30:00").bold() }
                    HStack { Text("付款金額").foregroundColor(.gray); Spacer(); Text("NT$ \(finalFee)").font(.title2).bold().foregroundColor(.red) }
                }
                .padding(.horizontal, 10)
                Spacer().frame(height: 10)
                Button(action: { userVM.stopParking(amount: finalFee); dismiss() }) {
                    Text("完成").font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding().background(Color.black).cornerRadius(12)
                }
            }
            .padding(30).frame(maxWidth: 300).background(Color.white).cornerRadius(25).shadow(radius: 10)
        }
        .transition(.scale).zIndex(3)
    }
    
    // MARK: - 邏輯
    func startPayment() {
        if isFromMenu { return }
        if userVM.isParking {
            let parts = userVM.parkingDuration.split(separator: ":").map { Int($0) ?? 0 }
            if parts.count == 3 {
                let hours = parts[0]; let minutes = parts[1]
                let totalMinutes = hours * 60 + minutes
                let halfHours = (totalMinutes / 30) + 1
                finalFee = halfHours * 20
            } else { finalFee = 20 }
        } else { finalFee = 60 }
        
        withAnimation { isProcessing = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation { isProcessing = false; showSuccess = true }
        }
    }
}

// 小元件
struct PaymentRowItem: View {
    let iconName: String; let iconColor: Color; let title: String; let statusText: String; let statusColor: Color; let isImage: Bool
    var body: some View {
        HStack(spacing: 16) {
            Group {
                if isImage { Image(iconName).resizable().aspectRatio(contentMode: .fit) }
                else { Image(systemName: iconName).resizable().aspectRatio(contentMode: .fit).foregroundColor(iconColor) }
            }
            .frame(width: 28, height: 28)
            Text(title).font(.system(size: 16)).foregroundColor(.black)
            Spacer()
            Text(statusText).font(.system(size: 14)).foregroundColor(statusColor)
        }
        .padding(16)
    }
}

struct SettingRowItem: View {
    let iconName: String; let iconColor: Color; let title: String
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: iconName).resizable().aspectRatio(contentMode: .fit).frame(width: 24, height: 24).foregroundColor(iconColor).frame(width: 28)
            Text(title).font(.system(size: 16)).foregroundColor(.black)
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundColor(Color(uiColor: .systemGray3))
        }
        .padding(16)
    }
}

struct PaymentCardButton: View {
    let imageName: String; let color: Color; let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                Image(imageName).resizable().scaledToFit().frame(width: 100, height: 100)
                    .overlay(Group { if UIImage(named: imageName) == nil {
                        RoundedRectangle(cornerRadius: 8).stroke(Color.gray, style: StrokeStyle(lineWidth: 2, dash: [5])).overlay(Text(imageName).font(.caption).lineLimit(1))
                    }})
            }
            .frame(maxWidth: .infinity).frame(height: 140).background(Color.white).cornerRadius(16)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(color.opacity(0.3), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
    }
}
