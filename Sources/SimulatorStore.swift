import Foundation
import SwiftUI

enum PaymentService: String, CaseIterable, Identifiable, Codable {
    case wechat = "微信支付"
    case alipay = "支付宝"
    case icbc = "工商银行"
    case ccb = "建设银行"
    case unionpay = "云闪付"

    var id: String { rawValue }
    var subtitle: String {
        switch self {
        case .wechat: return "钱包 · 收付款 · 账单"
        case .alipay: return "余额 · 转账 · 生活服务"
        case .icbc: return "账户 · 存款 · 转账"
        case .ccb: return "账户 · 信用卡 · 明细"
        case .unionpay: return "银行卡 · 付款 · 优惠"
        }
    }
    var symbol: String {
        switch self {
        case .wechat: return "message.fill"
        case .alipay: return "a.circle.fill"
        case .icbc: return "building.columns.fill"
        case .ccb: return "building.2.fill"
        case .unionpay: return "creditcard.fill"
        }
    }
    var tint: Color {
        switch self {
        case .wechat: return Color(red: 0.10, green: 0.70, blue: 0.37)
        case .alipay: return Color(red: 0.05, green: 0.57, blue: 0.91)
        case .icbc: return Color(red: 0.78, green: 0.12, blue: 0.16)
        case .ccb: return Color(red: 0.10, green: 0.35, blue: 0.72)
        case .unionpay: return Color(red: 0.83, green: 0.22, blue: 0.18)
        }
    }
    var startingBalance: Double {
        switch self {
        case .wechat: return 268.50
        case .alipay: return 1580.00
        case .icbc: return 12860.32
        case .ccb: return 6380.16
        case .unionpay: return 520.00
        }
    }
}

struct DemoTransaction: Identifiable, Codable {
    var id = UUID()
    var service: String
    var title: String
    var amount: Double
    var date: Date = Date()
    var isIncome: Bool
}

@MainActor
final class SimulatorStore: ObservableObject {
    @Published var balances: [String: Double] = [:]
    @Published var transactions: [DemoTransaction] = []

    private let storageKey = "ChinaPaymentSimulator.LocalDemoData.v1"

    init() {
        load()
        if balances.isEmpty {
            for service in PaymentService.allCases {
                balances[service.rawValue] = service.startingBalance
            }
            save()
        }
    }

    func balance(for service: PaymentService) -> Double {
        balances[service.rawValue] ?? service.startingBalance
    }

    func transfer(from service: PaymentService, to recipient: String, amount: Double) -> String? {
        guard amount > 0 else { return "请输入大于 0 的金额" }
        guard amount <= balance(for: service) else { return "模拟余额不足" }
        balances[service.rawValue, default: 0] -= amount
        transactions.insert(
            DemoTransaction(service: service.rawValue, title: "转账给\(recipient)", amount: amount, isIncome: false),
            at: 0
        )
        save()
        return nil
    }

    func receive(to service: PaymentService, from sender: String, amount: Double) -> String? {
        guard amount > 0 else { return "请输入大于 0 的金额" }
        balances[service.rawValue, default: 0] += amount
        transactions.insert(
            DemoTransaction(service: service.rawValue, title: "收到\(sender)的模拟款项", amount: amount, isIncome: true),
            at: 0
        )
        save()
        return nil
    }

    func reset() {
        balances.removeAll()
        transactions.removeAll()
        for service in PaymentService.allCases {
            balances[service.rawValue] = service.startingBalance
        }
        save()
    }

    private func save() {
        let payload = StorePayload(balances: balances, transactions: transactions)
        if let data = try? JSONEncoder().encode(payload) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let payload = try? JSONDecoder().decode(StorePayload.self, from: data) else { return }
        balances = payload.balances
        transactions = payload.transactions
    }
}

private struct StorePayload: Codable {
    var balances: [String: Double]
    var transactions: [DemoTransaction]
}
