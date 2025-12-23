import SwiftUI

struct ProfileEditView: View {
    // 模擬的會員資料 (使用 @State 讓使用者可以修改)
    @State private var name: String = "王小明"
    @State private var phoneNumber: String = "0912-345-678"
    @State private var email: String = "wang@example.com"
    @State private var licensePlate: String = "ABC-1234"
    
    // 控制是否顯示「儲存成功」的提示
    @State private var showAlert = false
    
    var body: some View {
        Form {
            // 第一區塊：頭像與更換
            Section {
                HStack {
                    Spacer()
                    VStack(spacing: 10) {
                        // 模擬原本的黃色頭像
                        ZStack {
                            Circle()
                                .fill(Color(red: 248/255, green: 242/255, blue: 196/255)) // 淡黃色背景
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: "person.fill")
                                .resizable()
                                .frame(width: 50, height: 50)
                                .foregroundColor(.gray)
                        }
                        .overlay(
                            // 右下角的相機小圖示
                            Image(systemName: "camera.fill")
                                .foregroundColor(.white)
                                .padding(6)
                                .background(Color.blue)
                                .clipShape(Circle())
                                .offset(x: 35, y: 35)
                        )
                        
                        Text("更換大頭貼")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                    .onTapGesture {
                        print("點擊更換頭貼")
                    }
                    Spacer()
                }
                .listRowBackground(Color.clear) // 讓背景透明，融入頁面
            }
            
            // 第二區塊：基本資料
            Section(header: Text("基本資料")) {
                HStack {
                    Text("姓名")
                        .frame(width: 80, alignment: .leading) // 固定標籤寬度
                        .foregroundColor(.gray)
                    TextField("請輸入姓名", text: $name)
                }
                
                HStack {
                    Text("手機")
                        .frame(width: 80, alignment: .leading)
                        .foregroundColor(.gray)
                    TextField("請輸入手機", text: $phoneNumber)
                        .keyboardType(.numberPad)
                }
                
                HStack {
                    Text("Email")
                        .frame(width: 80, alignment: .leading)
                        .foregroundColor(.gray)
                    TextField("請輸入 Email", text: $email)
                        .keyboardType(.emailAddress)
                }
            }
            
            // 第三區塊：車輛綁定 (根據您主頁的車牌資訊)
            Section(header: Text("車輛設定"), footer: Text("修改車牌後，停車折抵將自動套用至新車牌")) {
                HStack {
                    Text("車牌號碼")
                        .frame(width: 80, alignment: .leading)
                        .foregroundColor(.gray)
                    TextField("例如 ABC-1234", text: $licensePlate)
                        .autocapitalization(.allCharacters) // 自動大寫
                }
            }
            
            // 第四區塊：帳號安全
            Section {
                NavigationLink(destination: Text("修改密碼功能")) {
                    Text("修改密碼")
                        .foregroundColor(.primary)
                }
            }
            
            // 第五區塊：登出/刪除 (通常用紅色)
            Section {
                Button(action: {
                    print("登出")
                }) {
                    Text("登出會員")
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
        }
        .navigationTitle("會員資料維護")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // 右上角儲存按鈕
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("儲存") {
                    // 這裡執行儲存 API
                    showAlert = true
                }
            }
        }
        .alert("更新成功", isPresented: $showAlert) {
            Button("確定", role: .cancel) { }
        }
    }
}

// 預覽用
struct ProfileEditView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ProfileEditView()
        }
    }
}
