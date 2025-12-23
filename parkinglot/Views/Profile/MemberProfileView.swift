import SwiftUI

struct MemberProfileView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var userVM: UserViewModel
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemGroupedBackground).ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        
                        // 大頭貼
                        VStack {
                            ZStack(alignment: .bottomTrailing) {
                                Circle()
                                    .fill(Color(red: 253/255, green: 209/255, blue: 0/255)) // 黃色
                                    .frame(width: 100, height: 100)
                                Image(systemName: "person.fill")
                                    .resizable().scaledToFit().frame(width: 50).foregroundColor(.white)
                                
                                // 相機圖示
                                Image(systemName: "camera.circle.fill")
                                    .resizable().frame(width: 30, height: 30)
                                    .foregroundColor(.blue)
                                    .background(Circle().fill(.white))
                            }
                            
                            Button("更換大頭貼") {
                                // 這裡可以擴充相簿功能
                            }
                            .font(.caption)
                            .foregroundColor(.blue)
                        }
                        .padding(.top, 20)
                        
                        // 基本資料表單
                        VStack(alignment: .leading, spacing: 0) {
                            Text("基本資料").font(.caption).foregroundColor(.gray).padding(.leading).padding(.bottom, 5)
                            
                            VStack(spacing: 0) {
                                // 姓名
                                ProfileEditRow(label: "姓名", text: $userVM.name)
                                Divider().padding(.leading)
                                // 手機
                                ProfileEditRow(label: "手機", text: $userVM.phoneNumber)
                                Divider().padding(.leading)
                                // Email
                                ProfileEditRow(label: "Email", text: $userVM.email)
                            }
                            .background(Color.white)
                            .cornerRadius(10)
                        }
                        .padding(.horizontal)
                        
                        // 車輛綁定
                        VStack(alignment: .leading, spacing: 0) {
                            Text("車輛綁定").font(.caption).foregroundColor(.gray).padding(.leading).padding(.bottom, 5)
                            
                            VStack(spacing: 0) {
                                ProfileEditRow(label: "車牌", text: $userVM.licensePlate)
                            }
                            .background(Color.white)
                            .cornerRadius(10)
                            
                            Text("修改車牌後，正在進行的停車計費將重新計算")
                                .font(.caption2)
                                .foregroundColor(.gray)
                                .padding(.leading)
                                .padding(.top, 5)
                        }
                        .padding(.horizontal)
                        
                        // 登出按鈕
                        Button(action: {
                            // 這裡處理登出邏輯
                        }) {
                            Text("登出會員")
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(10)
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
                    }
                }
            }
            .navigationTitle("會員資料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        // 因為用了 @AppStorage，打字時其實已經存了
                        // 這裡只要關閉頁面就好
                        dismiss()
                    }
                    .bold()
                }
            }
        }
    }
}

// 每一列輸入框的樣式
struct ProfileEditRow: View {
    let label: String
    @Binding var text: String
    
    var body: some View {
        HStack {
            Text(label)
                .frame(width: 60, alignment: .leading)
                .foregroundColor(.black)
            
            TextField("請輸入\(label)", text: $text)
                .foregroundColor(.gray)
        }
        .padding()
    }
}
