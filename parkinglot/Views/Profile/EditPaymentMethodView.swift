import SwiftUI

struct EditPaymentMethodView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var userVM: UserViewModel
    
    // 表單暫存狀態
    @State var methodID: UUID?
    @State var name: String = ""
    @State var cardNumber: String = ""
    @State var expiryDate: String = ""
    @State var type: String = "CreditCard"
    
    // 編輯模式傳入的舊資料
    var editingMethod: PaymentMethod?
    
    var body: some View {
        Form {
            Section(header: Text("卡片資訊")) {
                Picker("支付類型", selection: $type) {
                    Text("信用卡 / 金融卡").tag("CreditCard")
                    Text("Line Pay").tag("LinePay")
                    Text("悠遊付").tag("EasyCard")
                }
                
                TextField("自訂名稱 (例：玉山卡)", text: $name)
                
                if type == "CreditCard" {
                    TextField("卡號 (16碼)", text: $cardNumber)
                        .keyboardType(.numberPad)
                    
                    TextField("到期日 (MM/YY)", text: $expiryDate)
                        .keyboardType(.numbersAndPunctuation)
                } else {
                    HStack {
                        Text("連結狀態")
                        Spacer()
                        Text("已驗證").foregroundColor(.green)
                    }
                }
            }
            
            Section {
                Button(action: save) {
                    Text("儲存設定")
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.blue)
                }
            }
        }
        .navigationTitle(editingMethod == nil ? "新增支付方式" : "編輯支付資訊")
        .onAppear {
            if let method = editingMethod {
                methodID = method.id
                name = method.name
                cardNumber = method.cardNumber
                expiryDate = method.expiryDate
                type = method.type
            }
        }
    }
    
    func save() {
        let newMethod = PaymentMethod(
            id: methodID ?? UUID(),
            name: name.isEmpty ? type : name,
            type: type,
            cardNumber: cardNumber,
            expiryDate: expiryDate,
            isDefault: false
        )
        userVM.updatePaymentMethod(newMethod)
        dismiss()
    }
}
