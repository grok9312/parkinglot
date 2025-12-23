import Foundation

struct APIConfig {
    // 這裡存放你的 TDX (交通部資料平臺) 金鑰
    // 申請網址：https://tdx.transportdata.tw/
    
    // 你的 Client ID (Client Id)
    static let clientId = "D1397013-22f9a966-79f8-4d56"
    
    // 你的 Client Secret (Client Secret)
    static let clientSecret = "08bb0b79-4288-4db0-8835-3ab853966bf5"

    // TDX 認證網址 (取得 Token 用)
    static let authUrl = "https://tdx.transportdata.tw/auth/realms/TDXConnect/protocol/openid-connect/token"
        
    // 台中市路外停車場資料網址
    static let parkingUrl = "https://tdx.transportdata.tw/api/basic/v1/Parking/OffStreet/CarPark/City/Taichung?%24format=JSON"
}
