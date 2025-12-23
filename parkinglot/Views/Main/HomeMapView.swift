import SwiftUI
import MapKit

struct HomeMapView: View {
    // 1. 地圖邏輯
    @StateObject private var viewModel = MapViewModel()
    
    // 2. 使用者資料庫
    @StateObject private var userVM = UserViewModel()
    
    // 3. 介面控制開關
    @State private var showProfile = false
    @State private var showPayment = false
    @State private var showScanner = false
    @State private var searchText = ""
    
    // 縮放門檻
    let zoomThreshold: Double = 0.05
    
    var shouldShowParking: Bool {
        return viewModel.region.span.latitudeDelta < zoomThreshold
    }
    
    // 定義品牌黃色
    let brandYellow = Color(red: 253/255, green: 209/255, blue: 0/255)
    
    var body: some View {
        ZStack(alignment: .leading) {
            
            // --- 底層地圖 ---
            ZStack(alignment: .top) {
                Map(
                    coordinateRegion: $viewModel.region,
                    showsUserLocation: true,
                    annotationItems: shouldShowParking ? viewModel.parkingLots : []
                ) { lot in
                    MapAnnotation(coordinate: lot.coordinate) {
                        VStack(spacing: 0) {
                            Image(systemName: "car.circle.fill")
                                .resizable()
                                .foregroundColor(.blue)
                                .frame(width: 30, height: 30)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(radius: 2)
                            
                            Text(lot.name)
                                .font(.caption)
                                .padding(4)
                                .background(Color.white.opacity(0.8))
                                .cornerRadius(4)
                                .offset(y: 2)
                        }
                        .onTapGesture {
                            print("點擊了: \(lot.name)")
                        }
                    }
                }
                .ignoresSafeArea()
                .accentColor(.blue)
                
                // --- 頂部控制列 ---
                VStack {
                    HStack(spacing: 12) {
                        // 1. 漢堡選單
                        Button(action: {
                            withAnimation { showProfile = true }
                        }) {
                            Image(systemName: "line.horizontal.3")
                                .font(.title2)
                                .foregroundColor(.black)
                                .padding()
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(radius: 3)
                        }
                        
                        // 2. 搜尋欄 (✅ 修正重點)
                        HStack {
                            // 放大鏡按鈕 (點擊也可搜尋)
                            Button(action: {
                                viewModel.searchLocation(text: searchText)
                                hideKeyboard()
                            }) {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.gray)
                            }
                            
                            // 輸入框 (按下 Enter 觸發搜尋)
                            TextField("搜尋地點...", text: $searchText)
                                .onSubmit {
                                    viewModel.searchLocation(text: searchText)
                                    hideKeyboard() // 搜尋後收起鍵盤
                                }
                        }
                        .padding(12)
                        .background(Color.white)
                        .cornerRadius(25)
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(brandYellow, lineWidth: 2)
                        )
                        .shadow(radius: 3)
                        
                        // 3. 掃描按鈕
                        Button(action: { showScanner = true }) {
                            Image(systemName: "qrcode.viewfinder")
                                .font(.title2)
                                .foregroundColor(.black)
                                .padding()
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(radius: 3)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 50)
                    
                    Spacer()
                    
                    // --- 右下角功能按鈕 ---
                    HStack {
                        Spacer()
                        VStack(spacing: 15) {
                            // 縮放按鈕
                            VStack(spacing: 0) {
                                Button(action: { viewModel.zoomIn() }) {
                                    Image(systemName: "plus")
                                        .font(.title2)
                                        .frame(width: 45, height: 45)
                                        .foregroundColor(.black)
                                }
                                Divider().frame(width: 30)
                                Button(action: { viewModel.zoomOut() }) {
                                    Image(systemName: "minus")
                                        .font(.title2)
                                        .frame(width: 45, height: 45)
                                        .foregroundColor(.black)
                                }
                            }
                            .background(Color.white)
                            .cornerRadius(8)
                            .shadow(radius: 4)
                            
                            // 支付按鈕
                            Button(action: {
                                showPayment = true
                            }) {
                                Image(systemName: "dollarsign.circle.fill")
                                    .resizable()
                                    .frame(width: 60, height: 60)
                                    .foregroundColor(brandYellow)
                                    .background(Color.black)
                                    .clipShape(Circle())
                                    .shadow(radius: 4)
                            }
                        }
                        .padding()
                        .padding(.bottom, 30)
                    }
                }
            }
            
            // --- 側邊選單 ---
            if showProfile {
                ProfileMenuView(showProfile: $showProfile, userVM: userVM)
                    .frame(width: UIScreen.main.bounds.width)
                    .transition(.move(edge: .leading))
                    .zIndex(2)
            }
        }
        // --- 彈窗 ---
        .sheet(isPresented: $showPayment) {
            PaymentView(userVM: userVM, isFromMenu: false)
        }
        .fullScreenCover(isPresented: $showScanner) {
            QRScannerView(userVM: userVM)
        }
    }
    
    // 輔助函式：收起鍵盤
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

struct HomeMapView_Previews: PreviewProvider {
    static var previews: some View {
        HomeMapView()
    }
}
