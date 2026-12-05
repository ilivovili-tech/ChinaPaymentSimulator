# ChinaPaymentSimulator

中国支付软件综合模拟器（iOS / SwiftUI）。

## 当前开发版本
- 微信支付、支付宝、工商银行、建设银行、云闪付五个平台入口
- 首页、钱包、交易记录、虚拟银行卡、个人设置
- 本地虚拟余额、模拟转账、模拟收款
- 本地交易记录、数据持久化与重置
- GitHub Actions 自动构建未签名 IPA
- iOS 16.0 及以上

## 构建
项目使用 XcodeGen。GitHub Actions 可通过 Actions -> Build iOS IPA -> Run workflow 手动触发，也会在 main 分支 push 后自动构建。

构建产物：Actions -> 对应运行记录 -> Artifacts -> ChinaPaymentSimulator-unsigned-IPA。

## 安全说明
本项目仅用于 UI 与交互演示。所有账户、余额、银行卡号及交易均为虚构数据。应用不连接银行或支付网络，不执行真实付款，不生成可用于真实交易的支付码或真实金融凭证。页面会持续显示模拟标识。

IPA 为未签名构建产物，安装前需要使用用户自己的签名工具完成签名。
