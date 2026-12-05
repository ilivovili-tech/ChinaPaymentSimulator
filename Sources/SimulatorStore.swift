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
    @Published private(set) var balances: [String: Double] = [:]
    @Published private(set) var transactions: [DemoTransaction] = []

    private let storageKey = "ChinaPaymentSimulator.LocalDemoData.v1"
    private let transactionLimit = 500

    init() {
        load()
        for service in PaymentService.allCases where balances[service.rawValue] == nil {
            balances[service.rawValue] = service.startingBalance
        }
        save()
    }

    func balance(for service: PaymentService) -> Double {
        balances[service.rawValue] ?? service.startingBalance
    }

    func transfer(from service: PaymentService, to recipient: String, amount: Double) -> String? {
        let name = recipient.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return "请填写演示对象名称" }
        guard amount.isFinite, amount > 0 else { return "请输入有效金额" }
        let value = (amount * 100).rounded() / 100
        guard value > 0 else { return "金额至少为 0.01 元" }
        guard value <= balance(for: service) else { return "模拟余额不足" }

        balances[service.rawValue, default: 0] -= value
        appendTransaction(
            DemoTransaction(service: service.rawValue, title: "转账给\(name)", amount: value, isIncome: false)
        )
        save()
        return nil
    }

    func receive(to service: PaymentService, from sender: String, amount: Double) -> String? {
        let name = sender.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return "请填写演示对象名称" }
        guard amount.isFinite, amount > 0 else { return "请输入有效金额" }
        let value = (amount * 100).rounded() / 100
        guard value > 0 else { return "金额至少为 0.01 元" }

        let newBalance = balance(for: service) + value
        guard newBalance.isFinite else { return "金额超出模拟器可处理范围" }
        balances[service.rawValue] = newBalance
        appendTransaction(
            DemoTransaction(service: service.rawValue, title: "收到\(name)的模拟款项", amount: value, isIncome: true)
        )
        save()
        return nil
    }

    func reset() {
        balances = Dictionary(uniqueKeysWithValues: PaymentService.allCases.map {
            ($0.rawValue, $0.startingBalance)
        })
        transactions = []
        save()
    }

    private func appendTransaction(_ transaction: DemoTransaction) {
        transactions.insert(transaction, at: 0)
        if transactions.count > transactionLimit {
            transactions = Array(transactions.prefix(transactionLimit))
        }
    }

    private func save() {
        let payload = StorePayload(balances: balances, transactions: transactions)
        guard let data = try? JSONEncoder().encode(payload) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let payload = try? JSONDecoder().decode(StorePayload.self, from: data) else { return }
        balances = payload.balances.filter { $0.value.isFinite && $0.value >= 0 }
        transactions = Array(payload.transactions.filter {
            $0.amount.isFinite && $0.amount > 0
        }.prefix(transactionLimit))
    }
}

private struct StorePayload: Codable {
    var balances: [String: Double]
    var transactions: [DemoTransaction]
}
