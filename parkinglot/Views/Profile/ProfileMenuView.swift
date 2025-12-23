import SwiftUI

struct ProfileMenuView: View {
    @Binding var showProfile: Bool
    @ObservedObject var userVM: UserViewModel
    
    let parkingLocation = "中央公園地下停車場"
    
    // 定義您的品牌黃色 #FDD100
    let brandYellow = Color(red: 253/255, green: 209/255, blue: 0/255)
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .topTrailing) {
                // 1. 背景改回淺灰色 (iOS 標準設定頁背景)
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        
                        // --- 頂部頭像區塊 ---
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    // 2. 強調色：大頭貼背景用黃色
                                    .fill(brandYellow)
                                    .frame(width: 80, height: 80)
                                Image(systemName: "person.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 40)
                                    .foregroundColor(.white) // 改成白色比較好看，或維持 .gray 也可以
                            }
                            
                            Text(userVM.name)
                                .font(.title2)
                                .bold()
                        }
                        .padding(.top, 40)
                        
                        // --- 功能選單列表 ---
                        VStack(spacing: 0) {
                            // 1. 會員資料維護
                            NavigationLink(destination: MemberProfileView(userVM: userVM)) {
                                MenuRow(title: "會員資料維護")
                            }
                            Divider().padding(.leading)
                            
                            // 2. 支付
                            NavigationLink(destination: PaymentView(userVM: userVM, isFromMenu: true)) {
                                MenuRow(title: "支付")
                            }
                            Divider().padding(.leading)
                            
                            // 3. 通知
                            NavigationLink(destination: NotificationsView()) {
                                MenuRow(title: "通知")
                            }
                        }
                        .background(Color.white)
                        .cornerRadius(12)
                        .padding(.horizontal, 20)
                        
                        // --- 停車資訊區塊 ---
                        VStack(alignment: .leading, spacing: 16) {
                            // 3. 強調色：數據欄位的背景也用黃色
                            ParkingInfoRow(label: "車牌號碼", value: userVM.licensePlate, highlightColor: brandYellow)
                            
                            ParkingInfoRow(label: "已停時長", value: userVM.parkingDuration, highlightColor: brandYellow)
                            
                            ParkingInfoRow(label: "停車場", value: parkingLocation, highlightColor: brandYellow)
                        }
                        .padding(.horizontal, 30)
                        .padding(.top, 10)
                        
                        Spacer()
                    }
                    .padding(.bottom, 30)
                }
                
                // 右上角 X 關閉按鈕
                Button(action: {
                    withAnimation {
                        showProfile = false
                    }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 30))
                        .foregroundColor(Color(UIColor.systemGray2))
                        .padding()
                }
                .padding(.top, 5)
            }
            .navigationTitle("")
            .navigationBarHidden(true)
        }
    }
}

// --- 共用小元件 ---

struct MenuRow: View {
    let title: String
    var body: some View {
        HStack {
            Text(title).font(.system(size: 16)).foregroundColor(.black)
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(Color(UIColor.systemGray3)).font(.system(size: 14))
        }
        .padding().contentShape(Rectangle())
    }
}

struct ParkingInfoRow: View {
    let label: String
    let value: String
    // 接收強調顏色
    let highlightColor: Color
    
    var body: some View {
        HStack(spacing: 15) {
            Text(label)
                .foregroundColor(.gray)
                .font(.system(size: 16))
                .frame(width: 80, alignment: .leading)
            
            Text(value)
                .font(.system(size: 16))
                .padding(.vertical, 6)
                .padding(.horizontal, 10)
                // 這裡使用傳進來的強調色 (黃色)
                .background(highlightColor)
                .cornerRadius(4)
        }
    }
}

// 預覽
struct ProfileMenuView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileMenuView(showProfile: .constant(true), userVM: UserViewModel())
    }
}
