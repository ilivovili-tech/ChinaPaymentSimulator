import SwiftUI

enum MainTab: String, CaseIterable {
    case home = "首页", wallet = "钱包", activity = "交易", cards = "银行卡", profile = "我的"
}

struct RootView: View {
    @State private var selection: MainTab = .home
    var body: some View {
        TabView(selection: $selection) {
            HomeView().tabItem { Label("首页", systemImage: "square.grid.2x2.fill") }.tag(MainTab.home)
            WalletView().tabItem { Label("钱包", systemImage: "wallet.pass.fill") }.tag(MainTab.wallet)
            ActivityView().tabItem { Label("交易", systemImage: "list.bullet.rectangle") }.tag(MainTab.activity)
            CardsView().tabItem { Label("银行卡", systemImage: "creditcard.fill") }.tag(MainTab.cards)
            ProfileView().tabItem { Label("我的", systemImage: "person.crop.circle") }.tag(MainTab.profile)
        }
    }
}

struct DemoNotice: View {
    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: "info.circle.fill")
            Text("模拟器 · 仅供界面与流程演示，不具备真实支付功能")
                .font(.system(size: 11, weight: .medium))
        }
        .foregroundStyle(Color.orange).padding(.horizontal, 12).padding(.vertical, 9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.10), in: RoundedRectangle(cornerRadius: 10))
    }
}

struct HomeView: View {
    @EnvironmentObject private var store: SimulatorStore
    @State private var showTransfer = false
    @State private var showReceive = false
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    DemoNotice()
                    VStack(alignment: .leading, spacing: 5) {
                        Text("你好，欢迎使用").font(.system(size: 14)).foregroundStyle(.secondary)
                        Text("中国支付模拟器").font(.system(size: 27, weight: .bold))
                    }
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("五大平台模拟总资产").font(.system(size: 13)).foregroundStyle(.white.opacity(0.8))
                            Text(totalBalance, format: .currency(code: "CNY"))
                                .font(.system(size: 27, weight: .bold, design: .rounded)).foregroundStyle(.white)
                            Text("全部为本地虚拟数据").font(.system(size: 11)).foregroundStyle(.white.opacity(0.75))
                        }
                        Spacer()
                        Image(systemName: "chart.pie.fill").font(.system(size: 38)).foregroundStyle(.white.opacity(0.8))
                    }
                    .padding(20).background(LinearGradient(colors: [Color.blue, Color.cyan], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 18))
                    Text("支付平台").font(.system(size: 19, weight: .bold))
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(PaymentService.allCases) { service in
                            NavigationLink { if service == .wechat { WeChatServiceView() } else { ServiceDashboardView(service: service) } } label: {
                                ServiceTile(service: service, balance: store.balance(for: service))
                            }.buttonStyle(.plain)
                        }
                    }
                    Text("快捷功能").font(.system(size: 19, weight: .bold))
                    HStack(spacing: 12) {
                        QuickAction(title: "模拟转账", icon: "arrow.up.right", color: .blue) { showTransfer = true }
                        QuickAction(title: "模拟收款", icon: "arrow.down.left", color: .green) { showReceive = true }
                    }
                }.padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("首页").navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showTransfer) { DemoMoneySheet(service: .wechat, isReceive: false) }
            .sheet(isPresented: $showReceive) { DemoMoneySheet(service: .alipay, isReceive: true) }
        }
    }
    private var totalBalance: Double {
        PaymentService.allCases.reduce(0) { $0 + store.balance(for: $1) }
    }
}

struct ServiceTile: View {
    let service: PaymentService
    let balance: Double
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: service.symbol).font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(service.tint).frame(width: 42, height: 42)
                    .background(service.tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .bold)).foregroundStyle(.tertiary)
            }
            Text(service.rawValue).font(.system(size: 16, weight: .bold)).foregroundStyle(.primary)
            Text(balance, format: .currency(code: "CNY")).font(.system(size: 15, weight: .semibold, design: .rounded)).foregroundStyle(.primary)
            Text(service.subtitle).font(.system(size: 10)).foregroundStyle(.secondary).lineLimit(1)
            Text("演示账户").font(.system(size: 10, weight: .medium)).foregroundStyle(service.tint)
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(service.tint.opacity(0.16), lineWidth: 1))
    }
}

struct QuickAction: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon).font(.system(size: 14, weight: .semibold))
                .frame(maxWidth: .infinity).padding(15)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 13))
        }.tint(color)
    }
}

struct WalletView: View {
    @EnvironmentObject private var store: SimulatorStore
    var body: some View {
        NavigationStack {
            List {
                Section {
                    DemoNotice().listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                    ForEach(PaymentService.allCases) { service in
                        NavigationLink { if service == .wechat { WeChatServiceView() } else { ServiceDashboardView(service: service) } } label: {
                            HStack(spacing: 12) {
                                Image(systemName: service.symbol).foregroundStyle(service.tint).font(.title2).frame(width: 34)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(service.rawValue).font(.system(size: 15, weight: .semibold))
                                    Text("虚拟可用余额").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(store.balance(for: service), format: .currency(code: "CNY"))
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                            }.padding(.vertical, 5)
                        }
                    }
                } header: { Text("我的模拟账户") }
            }.navigationTitle("钱包")
        }
    }
}

struct ActivityView: View {
    @EnvironmentObject private var store: SimulatorStore
    @State private var searchText = ""
    @State private var filter: ActivityFilter = .all
    @State private var selectedTransaction: DemoTransaction?

    private var filteredTransactions: [DemoTransaction] {
        store.transactions.filter { item in
            let matchesType = filter == .all
                || (filter == .income && item.isIncome)
                || (filter == .expense && !item.isIncome)
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = query.isEmpty
                || item.title.localizedCaseInsensitiveContains(query)
                || item.service.localizedCaseInsensitiveContains(query)
            return matchesType && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    DemoNotice().listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                    Picker("交易类型", selection: $filter) {
                        ForEach(ActivityFilter.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                }

                if filteredTransactions.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: searchText.isEmpty ? "tray" : "magnifyingglass")
                            .font(.system(size: 30)).foregroundStyle(.secondary)
                        Text(searchText.isEmpty ? "暂无符合条件的模拟交易" : "没有找到相关记录")
                            .font(.headline)
                        Text("交易仅保存在本机，可在各平台页面创建模拟记录")
                            .font(.caption).foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 35)
                    .listRowSeparator(.hidden)
                } else {
                    Section("\(filteredTransactions.count) 条模拟记录") {
                        ForEach(filteredTransactions) { item in
                            HStack(spacing: 12) {
                                Image(systemName: item.isIncome ? "arrow.down.left.circle.fill" : "arrow.up.right.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(item.isIncome ? .green : .blue)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.title).font(.system(size: 14, weight: .medium))
                                    Text("\(item.service) · \(item.date.formatted(date: .numeric, time: .shortened))")
                                        .font(.caption2).foregroundStyle(.secondary)
                                    Text("本地模拟记录").font(.system(size: 10, weight: .medium)).foregroundStyle(.orange)
                                }
                                Spacer()
                                Text("\(item.isIncome ? "+" : "−")¥\(item.amount, specifier: "%.2f")")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .foregroundStyle(item.isIncome ? .green : .primary)
                            }
                            .padding(.vertical, 4)
                            .contentShape(Rectangle())
                            .onTapGesture { selectedTransaction = item }
                        }
                    }
                }
            }
            .navigationTitle("交易记录")
            .searchable(text: $searchText, prompt: "搜索平台或交易对象")
            .sheet(item: $selectedTransaction) { item in
                TransactionDetailSheet(transaction: item)
            }
        }
    }
}

enum ActivityFilter: String, CaseIterable, Identifiable {
    case all, income, expense
    var id: String { rawValue }
    var title: String {
        switch self {
        case .all: return "全部"
        case .income: return "收入"
        case .expense: return "支出"
        }
    }
}

struct DemoBankCard: Identifiable {
    let id = UUID()
    let bankName: String
    let maskedNumber: String
    let cardType: String
    let note: String
}

struct CardsView: View {
    @State private var selectedCard: DemoBankCard?
    @State private var showAddNotice = false

    private let cards = [
        DemoBankCard(bankName: "工商银行", maskedNumber: "6217 **** **** 1024", cardType: "借记卡 · 演示卡", note: "用于展示银行账户卡片布局，不关联工商银行账户。"),
        DemoBankCard(bankName: "建设银行", maskedNumber: "4367 **** **** 2088", cardType: "借记卡 · 演示卡", note: "用于展示银行卡详情和状态，不具备支付或转账能力。"),
        DemoBankCard(bankName: "云闪付演示卡", maskedNumber: "6222 **** **** 3306", cardType: "虚构卡片 · 演示卡", note: "仅用于应用界面测试，不代表任何真实银行卡。")
    ]

    var body: some View {
        NavigationStack {
            List {
                DemoNotice().listRowBackground(Color.clear)
                Section {
                    ForEach(cards) { card in
                        Button {
                            selectedCard = card
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10).fill(Color.blue.gradient)
                                    Image(systemName: "creditcard.fill").font(.title3).foregroundStyle(.white)
                                }
                                .frame(width: 42, height: 34)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(card.bankName).font(.system(size: 14, weight: .semibold)).foregroundStyle(.primary)
                                    Text(card.maskedNumber).font(.system(size: 12, design: .monospaced)).foregroundStyle(.secondary)
                                    Text("虚构卡号 · 不可用于交易").font(.caption2).foregroundStyle(.orange)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                            }
                            .padding(.vertical, 5)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    HStack {
                        Text("虚拟银行卡")
                        Spacer()
                        Text("\(cards.count) 张演示卡").font(.caption2)
                    }
                } footer: {
                    Text("点击卡片查看演示详情。所有卡号均为虚构占位信息，不可绑定、付款、提现或进行真实金融交易。")
                }

                Section {
                    Button {
                        showAddNotice = true
                    } label: {
                        Label("添加演示卡片", systemImage: "plus.circle")
                    }
                    .alert("演示功能", isPresented: $showAddNotice) {
                        Button("知道了", role: .cancel) {}
                    } message: {
                        Text("当前版本提供固定的虚构卡片样例。添加真实银行卡、读取卡片信息及支付功能均未开放。")
                    }
                }
            }
            .navigationTitle("银行卡")
            .sheet(item: $selectedCard) { card in
                DemoBankCardDetailSheet(card: card)
            }
        }
    }
}

struct DemoBankCardDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    let card: DemoBankCard

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 18)
                                .fill(LinearGradient(colors: [.blue, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing))
                            VStack(alignment: .leading, spacing: 18) {
                                HStack {
                                    Image(systemName: "creditcard.fill")
                                    Text(card.bankName).font(.headline)
                                    Spacer()
                                    Text("模拟").font(.caption.weight(.bold))
                                }
                                Text(card.maskedNumber)
                                    .font(.system(size: 19, weight: .semibold, design: .monospaced))
                                Text(card.cardType).font(.caption)
                            }
                            .foregroundStyle(.white)
                            .padding(18)
                        }
                        .frame(height: 145)
                        Text("虚构银行卡 · 不可用于真实交易")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.orange)
                    }
                    .padding(.vertical, 10)
                    .listRowBackground(Color.clear)
                }
                Section("卡片信息") {
                    LabeledContent("发卡行样式", value: card.bankName)
                    LabeledContent("卡号", value: card.maskedNumber)
                    LabeledContent("卡片类型", value: card.cardType)
                    LabeledContent("状态", value: "仅供界面演示")
                    LabeledContent("支付能力", value: "未启用")
                }
                Section("说明") {
                    Text(card.note)
                    Text("本页面不会读取 NFC、芯片、银行卡账户或银行服务器，也不会生成付款码。")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("演示卡片详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}

struct ProfileView: View {
    @EnvironmentObject private var store: SimulatorStore
    @State private var showReset = false
    var body: some View {
        NavigationStack {
            List {
                Section {
                    DemoNotice().listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                    HStack(spacing: 14) {
                        Image(systemName: "person.crop.circle.fill").font(.system(size: 48)).foregroundStyle(.blue)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("演示用户").font(.system(size: 18, weight: .bold))
                            Text("本地模拟账户 · 无真实身份信息").font(.caption).foregroundStyle(.secondary)
                        }
                    }.padding(.vertical, 8)
                }
                Section("模拟器设置") {
                    LabeledContent("版本", value: "1.0.0 · 初始开发版")
                    LabeledContent("数据存储", value: "仅本机")
                    LabeledContent("网络连接", value: "不连接支付网络")
                    Button(role: .destructive) { showReset = true } label: {
                        Label("重置全部模拟数据", systemImage: "arrow.counterclockwise")
                    }
                }
                Section {
                    Text("本应用仅用于 UI、交互与软件开发测试。所有余额、账户和交易均为虚构数据，不代表任何金融机构账户状态。")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("我的")
            .confirmationDialog("确定重置全部模拟数据？", isPresented: $showReset, titleVisibility: .visible) {
                Button("重置数据", role: .destructive) { store.reset() }
                Button("取消", role: .cancel) {}
            }
        }
    }
}



struct ServiceGlyph: View {
    let name: String
    let color: Color

    var body: some View {
        Canvas { context, size in
            var ctx = context
            ctx.scaleBy(x: size.width / 100, y: size.height / 100)
            let stroke = StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round)
            func line(_ points: [CGPoint], close: Bool = false) -> Path {
                var p = Path()
                guard let first = points.first else { return p }
                p.move(to: first)
                for point in points.dropFirst() { p.addLine(to: point) }
                if close { p.closeSubpath() }
                return p
            }
            func draw(_ path: Path, width: CGFloat = 7) {
                ctx.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
            }
            func fill(_ path: Path) { ctx.fill(path, with: .color(color)) }
            switch name {
            case "viewfinder":
                draw(line([CGPoint(x:12,y:34),CGPoint(x:12,y:12),CGPoint(x:34,y:12)]))
                draw(line([CGPoint(x:66,y:12),CGPoint(x:88,y:12),CGPoint(x:88,y:34)]))
                draw(line([CGPoint(x:12,y:66),CGPoint(x:12,y:88),CGPoint(x:34,y:88)]))
                draw(line([CGPoint(x:66,y:88),CGPoint(x:88,y:88),CGPoint(x:88,y:66)]))
                draw(line([CGPoint(x:30,y:53),CGPoint(x:45,y:67),CGPoint(x:72,y:38)]), width: 8)
            case "wallet.pass":
                var p=Path(); p.addRoundedRect(in:CGRect(x:10,y:18,width:80,height:64),cornerSize:CGSize(width:3,height:3)); draw(p)
                var flap=Path(); flap.move(to:CGPoint(x:60,y:39)); flap.addLine(to:CGPoint(x:90,y:39)); flap.addLine(to:CGPoint(x:90,y:66)); flap.addLine(to:CGPoint(x:60,y:66)); flap.addCurve(to:CGPoint(x:60,y:39),control1:CGPoint(x:45,y:66),control2:CGPoint(x:45,y:39)); draw(flap)
                var dot=Path(); dot.addEllipse(in:CGRect(x:64,y:49,width:7,height:7)); fill(dot)
            case "creditcard":
                var p=Path(); p.addRoundedRect(in:CGRect(x:12,y:24,width:76,height:52),cornerSize:CGSize(width:2,height:2)); draw(p)
                draw(line([CGPoint(x:17,y:39),CGPoint(x:83,y:39)]),width:9)
                draw(line([CGPoint(x:70,y:70),CGPoint(x:88,y:84)]),width:5)
            case "flame.fill":
                var p=Path(); p.move(to:CGPoint(x:53,y:8)); p.addCurve(to:CGPoint(x:79,y:80),control1:CGPoint(x:94,y:28),control2:CGPoint(x:94,y:65)); p.addCurve(to:CGPoint(x:22,y:80),control1:CGPoint(x:53,y:99),control2:CGPoint(x:7,y:96)); p.addCurve(to:CGPoint(x:53,y:8),control1:CGPoint(x:10,y:44),control2:CGPoint(x:48,y:38)); fill(p)
                var inner=Path(); inner.addEllipse(in:CGRect(x:39,y:57,width:24,height:28)); ctx.fill(inner,with:.color(.white))
            case "iphone":
                var p=Path(); p.addRoundedRect(in:CGRect(x:29,y:7,width:42,height:86),cornerSize:CGSize(width:5,height:5)); draw(p)
                draw(line([CGPoint(x:43,y:16),CGPoint(x:57,y:16)]),width:4)
                draw(line([CGPoint(x:50,y:35),CGPoint(x:50,y:66)]),width:5)
                draw(line([CGPoint(x:39,y:49),CGPoint(x:61,y:49)]),width:5)
                draw(line([CGPoint(x:50,y:35),CGPoint(x:43,y:43),CGPoint(x:57,y:43),CGPoint(x:50,y:35)]),width:3)
            case "checkmark.seal":
                var p=Path(); p.addEllipse(in:CGRect(x:16,y:16,width:68,height:68)); draw(p)
                draw(line([CGPoint(x:35,y:53),CGPoint(x:46,y:65),CGPoint(x:69,y:39)]),width:8)
            case "headphones":
                var p=Path(); p.addArc(center:CGPoint(x:50,y:48),radius:34,startAngle:.degrees(180),endAngle:.degrees(0),clockwise:false); draw(p)
                var l=Path(); l.addRoundedRect(in:CGRect(x:12,y:47,width:17,height:31),cornerSize:CGSize(width:8,height:8)); draw(l)
                var r=Path(); r.addRoundedRect(in:CGRect(x:71,y:47,width:17,height:31),cornerSize:CGSize(width:8,height:8)); draw(r)
            case "building.2":
                draw(line([CGPoint(x:8,y:86),CGPoint(x:92,y:86)]),width:5)
                var a=Path(); a.addRoundedRect(in:CGRect(x:16,y:33,width:29,height:53),cornerSize:CGSize(width:2,height:2)); draw(a)
                var b=Path(); b.addRoundedRect(in:CGRect(x:51,y:14,width:31,height:72),cornerSize:CGSize(width:2,height:2)); draw(b)
                for x in [25.0,36.0,61.0,73.0] { for y in [27.0,43.0,59.0] { var w=Path(); w.addRect(CGRect(x:x,y:y,width:4,height:5)); fill(w) } }
            case "flower":
                for i in 0..<8 { var p=Path(); p.addEllipse(in:CGRect(x:41,y:4,width:18,height:28)); ctx.translateBy(x:50,y:50); ctx.rotate(by:.degrees(Double(i)*45)); ctx.translateBy(x:-50,y:-50); fill(p); ctx.translateBy(x:50,y:50); ctx.rotate(by:.degrees(-Double(i)*45)); ctx.translateBy(x:-50,y:-50) }
                var center=Path(); center.addEllipse(in:CGRect(x:39,y:39,width:22,height:22)); fill(center)
            case "paperplane.circle":
                var ring=Path(); ring.addEllipse(in:CGRect(x:8,y:8,width:84,height:84)); draw(ring)
                draw(line([CGPoint(x:20,y:45),CGPoint(x:83,y:17),CGPoint(x:61,y:84),CGPoint(x:47,y:57),CGPoint(x:20,y:45)]),width:6)
                draw(line([CGPoint(x:47,y:57),CGPoint(x:83,y:17)]),width:5)
            case "tram.fill":
                draw(line([CGPoint(x:20,y:64),CGPoint(x:80,y:64)]),width:8)
                draw(line([CGPoint(x:25,y:49),CGPoint(x:75,y:49),CGPoint(x:84,y:59)]),width:8)
                draw(line([CGPoint(x:39,y:47),CGPoint(x:49,y:30),CGPoint(x:61,y:32)]),width:8)
                draw(line([CGPoint(x:30,y:77),CGPoint(x:70,y:77)]),width:5)
            case "shield.lefthalf.filled":
                var p=Path(); p.move(to:CGPoint(x:50,y:10)); p.addLine(to:CGPoint(x:87,y:23)); p.addLine(to:CGPoint(x:82,y:62)); p.addQuadCurve(to:CGPoint(x:50,y:91),control:CGPoint(x:70,y:83)); p.addQuadCurve(to:CGPoint(x:18,y:62),control:CGPoint(x:30,y:83)); p.addLine(to:CGPoint(x:13,y:23)); p.closeSubpath(); fill(p)
                var cut=Path(); cut.move(to:CGPoint(x:50,y:18)); cut.addLine(to:CGPoint(x:50,y:83)); cut.addLine(to:CGPoint(x:24,y:61)); cut.addLine(to:CGPoint(x:20,y:29)); cut.closeSubpath(); ctx.fill(cut,with:.color(.white))
            case "bed.double.fill":
                draw(line([CGPoint(x:12,y:82),CGPoint(x:12,y:38),CGPoint(x:88,y:38),CGPoint(x:88,y:82)]),width:7)
                draw(line([CGPoint(x:12,y:61),CGPoint(x:88,y:61)]),width:7)
                var a=Path(); a.addRoundedRect(in:CGRect(x:20,y:23,width:26,height:20),cornerSize:CGSize(width:8,height:8)); fill(a)
                var b=Path(); b.addRoundedRect(in:CGRect(x:54,y:23,width:26,height:20),cornerSize:CGSize(width:8,height:8)); fill(b)
            default:
                var p=Path(); p.addEllipse(in:CGRect(x:12,y:12,width:76,height:76)); draw(p, width:6)
            }
        }
        .accessibilityHidden(true)
    }
}

struct WeChatServiceView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFeature = ""
    @State private var showFeature = false
    private let pageBackground = Color(red: 0.933, green: 0.933, blue: 0.933)
    private let wxGreen = Color(red: 0.337, green: 0.678, blue: 0.451)
    private let wxBlue = Color(red: 0.29, green: 0.64, blue: 0.94)

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left").font(.system(size: 22)).foregroundStyle(Color.black)
                        .frame(width: 42, height: 44, alignment: .leading)
                }
                Spacer()
                Text("服务").font(.system(size: 18, weight: .semibold)).foregroundStyle(Color.black)
                Spacer()
                Button { openFeature("更多") } label: {
                    Image(systemName: "ellipsis").font(.system(size: 22, weight: .medium)).foregroundStyle(Color.black)
                        .frame(width: 42, height: 44, alignment: .trailing)
                }
            }
            .padding(.horizontal, 8).frame(height: 48)
            ScrollView(showsIndicators: false) {
                VStack(spacing: 8) {
                    HStack(spacing: 0) {
                        topAction("收付款", icon: "viewfinder")
                        topAction("钱包", icon: "wallet.pass", subtitle: "*****")
                    }
                    .frame(height: 149)
                    .background(wxGreen, in: RoundedRectangle(cornerRadius: 10))
                    servicePanel("金融理财", height: 163, items: [
                        ("信用卡还款", "creditcard", wxGreen),
                        ("理财通", "flame.fill", wxBlue)
                    ], top: 30, rowSpacing: 8)
                    servicePanel("生活服务", height: 235, items: [
                        ("手机充值", "iphone", wxBlue),
                        ("生活缴费", "checkmark.seal", wxGreen),
                        ("Q币充值", "headphones", wxBlue),
                        ("城市服务", "building.2", wxGreen),
                        ("腾讯公益", "flower", Color(red: 0.91, green: 0.36, blue: 0.36))
                    ], top: 28, rowSpacing: 28)
                    servicePanel("交通出行", height: 158, items: [
                        ("出行服务", "paperplane.circle", wxBlue),
                        ("火车票机票", "tram.fill", wxGreen),
                        ("滴滴出行", "shield.lefthalf.filled", Color(red: 0.95, green: 0.62, blue: 0.25)),
                        ("酒店民宿", "bed.double.fill", wxGreen)
                    ], top: 30, rowSpacing: 8)
                }
                .padding(.horizontal, 8).padding(.top, 4).padding(.bottom, 14)
            }
            .background(pageBackground)
        }
        .background(pageBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .preferredColorScheme(.light)
        .alert("模拟服务", isPresented: $showFeature) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text("\(selectedFeature)\n此入口仅用于界面演示，不连接真实微信或金融、生活服务系统。")
        }
    }

    private func topAction(_ title: String, icon: String, subtitle: String? = nil) -> some View {
        Button { openFeature(title) } label: {
            VStack(spacing: 13) {
                ServiceGlyph(name: icon, color: .white).frame(width: 42, height: 42)
                Text(title).font(.system(size: 16, weight: .medium))
                if let subtitle { Text(subtitle).font(.system(size: 12)).foregroundStyle(.white.opacity(0.55)) }
            }
            .foregroundStyle(.white).frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }.buttonStyle(.plain)
    }

    private func servicePanel(_ title: String, height: CGFloat, items: [(String, String, Color)], top: CGFloat, rowSpacing: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(.system(size: 14)).foregroundStyle(Color(white: 0.48))
                .padding(.leading, 16).padding(.top, 17)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 4), alignment: .center, spacing: rowSpacing) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    Button { openFeature(item.0) } label: {
                        VStack(spacing: 13) {
                            ServiceGlyph(name: item.1, color: item.2).frame(width: 39, height: 39)
                            Text(item.0).font(.system(size: 15)).foregroundStyle(.primary)
                                .lineLimit(1).minimumScaleFactor(0.8)
                        }
                        .frame(maxWidth: .infinity).contentShape(Rectangle())
                    }.buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8).padding(.top, top)
            Spacer(minLength: 0)
        }
        .frame(height: height).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 10))
    }

    private func openFeature(_ name: String) {
        selectedFeature = name
        showFeature = true
    }
}

struct ServiceDashboardView: View {
    @EnvironmentObject private var store: SimulatorStore
    let service: PaymentService
    @State private var showTransfer = false
    @State private var showReceive = false
    @State private var showFeatureNotice = false
    @State private var featureMessage = ""
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                DemoNotice()
                VStack(spacing: 8) {
                    Image(systemName: service.symbol).font(.system(size: 32)).foregroundStyle(service.tint)
                    Text(service.rawValue).font(.system(size: 22, weight: .bold))
                    Text("演示账户可用余额").font(.caption).foregroundStyle(.secondary)
                    Text(store.balance(for: service), format: .currency(code: "CNY"))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                    Text("虚拟数据 · 非真实账户").font(.caption2).foregroundStyle(.orange)
                }.frame(maxWidth: .infinity).padding(24)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
                HStack(spacing: 12) {
                    actionButton("模拟转账", icon: "arrow.up.right", color: service.tint) { showTransfer = true }
                    actionButton("模拟收款", icon: "arrow.down.left", color: .green) { showReceive = true }
                }
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("最近交易").font(.headline)
                        Spacer()
                        Text("仅本地模拟").font(.caption2).foregroundStyle(.orange)
                    }
                    if recentTransactions.isEmpty {
                        HStack(spacing: 10) {
                            Image(systemName: "clock").foregroundStyle(.secondary)
                            Text("还没有该平台的模拟交易").font(.subheadline).foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading).padding(14)
                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                    } else {
                        ForEach(recentTransactions) { item in
                            HStack(spacing: 10) {
                                Image(systemName: item.isIncome ? "arrow.down.left.circle.fill" : "arrow.up.right.circle.fill")
                                    .foregroundStyle(item.isIncome ? .green : .blue)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(item.title).font(.system(size: 13, weight: .medium))
                                    Text(item.date.formatted(date: .numeric, time: .shortened))
                                        .font(.caption2).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text("\(item.isIncome ? "+" : "−")¥\(item.amount, specifier: "%.2f")")
                                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                            }
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 11))
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 12) {
                    Text("常用服务").font(.headline)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        serviceFeature("账户总览", "person.text.rectangle")
                        serviceFeature("交易明细", "doc.text")
                        serviceFeature("银行卡管理", "creditcard")
                        serviceFeature("安全中心", "lock.shield")
                    }
                }.frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: .leading, spacing: 8) {
                    Text("平台模拟说明").font(.headline)
                    Text(service.subtitle + "等页面正在分阶段完善。当前版本已支持独立虚拟余额、转账、收款和本地交易记录。")
                        .font(.subheadline).foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity, alignment: .leading).padding(16)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
            }.padding(16)
        }
        .background(Color(.systemGroupedBackground))
        .alert("功能说明", isPresented: $showFeatureNotice) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(featureMessage)
        }
        .navigationTitle(service.rawValue).navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showTransfer) { DemoMoneySheet(service: service, isReceive: false) }
        .sheet(isPresented: $showReceive) { DemoMoneySheet(service: service, isReceive: true) }
    }
    private var recentTransactions: [DemoTransaction] {
        Array(store.transactions.filter { $0.service == service.rawValue }.prefix(3))
    }

    private func actionButton(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon).font(.system(size: 14, weight: .semibold))
                .frame(maxWidth: .infinity).padding(16)
                .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
        }.tint(color)
    }
    private func serviceFeature(_ title: String, _ icon: String) -> some View {
        Button {
            featureMessage = "\(service.rawValue) · \(title)\n\n这是离线模拟功能入口。当前版本不会读取真实账户、连接银行服务器或执行金融操作。后续版本将在此处扩展本地演示内容。"
            showFeatureNotice = true
        } label: {
            HStack {
                Image(systemName: icon).foregroundStyle(service.tint)
                Text(title).font(.system(size: 13, weight: .medium))
                Spacer()
                Image(systemName: "chevron.right").font(.caption2).foregroundStyle(.tertiary)
            }
            .padding(13)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 11))
            .contentShape(RoundedRectangle(cornerRadius: 11))
        }
        .buttonStyle(.plain)
    }
}

struct DemoMoneySheet: View {
    @EnvironmentObject private var store: SimulatorStore
    @Environment(\.dismiss) private var dismiss
    let service: PaymentService
    let isReceive: Bool
    @State private var person = ""
    @State private var amount = ""
    @State private var message: String?
    @State private var showSuccess = false
    var body: some View {
        NavigationStack {
            Form {
                DemoNotice().listRowBackground(Color.clear)
                Section(isReceive ? "模拟付款方" : "模拟收款方") {
                    TextField(isReceive ? "例如：演示好友" : "例如：测试商户", text: $person)
                }
                Section("金额") {
                    HStack {
                        Text("¥").font(.title2)
                        TextField("0.00", text: $amount).keyboardType(.decimalPad).font(.system(size: 25, weight: .semibold))
                    }
                    Text("当前虚拟余额：\(store.balance(for: service), format: .currency(code: "CNY"))")
                        .font(.caption).foregroundStyle(.secondary)
                }
                if let message { Text(message).foregroundStyle(.red) }
                Section {
                    Button(isReceive ? "确认模拟收款" : "确认模拟转账") { submit() }
                        .frame(maxWidth: .infinity).font(.headline)
                }
                Text("此操作只修改本机模拟数据，不会向任何人或机构转账。")
                    .font(.caption).foregroundStyle(.secondary).listRowBackground(Color.clear)
            }
            .navigationTitle(isReceive ? "模拟收款" : "模拟转账")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("关闭") { dismiss() } } }
            .alert("模拟操作成功", isPresented: $showSuccess) {
                Button("完成") { dismiss() }
            } message: {
                Text("已更新本地演示余额和交易记录。没有发生真实资金转移。")
            }
        }
    }
    private func submit() {
        let value = Double(amount) ?? 0
        guard !person.trimmingCharacters(in: .whitespaces).isEmpty else {
            message = "请填写演示对象名称"; return
        }
        let error = isReceive
            ? store.receive(to: service, from: person, amount: value)
            : store.transfer(from: service, to: person, amount: value)
        if let error { message = error } else { message = nil; showSuccess = true }
    }
}


struct TransactionDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    let transaction: DemoTransaction

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 8) {
                        Image(systemName: transaction.isIncome ? "arrow.down.left.circle.fill" : "arrow.up.right.circle.fill")
                            .font(.system(size: 42))
                            .foregroundStyle(transaction.isIncome ? .green : .blue)
                        Text("\(transaction.isIncome ? "+" : "−")¥\(transaction.amount, specifier: "%.2f")")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                        Text("本地模拟交易 · 非真实资金流水")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .listRowBackground(Color.clear)
                }
                Section("记录信息") {
                    LabeledContent("交易类型", value: transaction.isIncome ? "模拟收入" : "模拟支出")
                    LabeledContent("所属平台", value: transaction.service)
                    LabeledContent("交易对象", value: transaction.title)
                    LabeledContent("记录时间", value: transaction.date.formatted(date: .complete, time: .shortened))
                    LabeledContent("记录编号", value: String(transaction.id.uuidString.prefix(8)))
                }
                Section {
                    Text("此详情仅用于应用界面和交互测试。记录由本应用在本机生成，不代表银行、支付机构或商户的真实交易凭证。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("模拟交易详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}
