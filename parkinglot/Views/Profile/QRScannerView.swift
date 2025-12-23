import SwiftUI

struct QRScannerView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var userVM: UserViewModel
    
    // 掃描線動畫狀態
    @State private var isScanning = false
    
    var body: some View {
        ZStack {
            // 1. 模擬相機黑色背景
            Color.black.ignoresSafeArea()
            
            VStack {
                Text("請掃描停車場 QR Code")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(.top, 50)
                
                Spacer()
                
                // 2. 掃描框框區域
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white, lineWidth: 4)
                        .frame(width: 250, height: 250)
                    
                    // 掃描線動畫
                    Rectangle()
                        .fill(Color.green)
                        .frame(width: 250, height: 2)
                        .offset(y: isScanning ? 125 : -125)
                        .animation(
                            Animation.linear(duration: 2).repeatForever(autoreverses: true),
                            value: isScanning
                        )
                }
                .onAppear {
                    isScanning = true
                }
                
                Spacer()
                
                // 3. 模擬按鈕 (因為模擬器不能掃，我們用按鈕代替)
                Button(action: {
                    // 動作：開始停車 -> 關閉頁面
                    userVM.startParking()
                    dismiss()
                }) {
                    Text("模擬掃描成功")
                        .font(.headline)
                        .foregroundColor(.black)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.yellow) // 亮黃色按鈕
                        .cornerRadius(10)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 20)
                
                // 取消按鈕
                Button("取消") {
                    dismiss()
                }
                .foregroundColor(.white)
                .padding(.bottom, 40)
            }
        }
    }
}
