# 該讀一下書了

一款使用 SwiftUI 製作的學習專注 App，協助使用者記錄學習時間、設定每週目標，並透過 AI 教練取得學習建議。

## App 功能

- 本機帳號註冊與登入
- 多帳號資料分離，每個帳號只會看到自己的學習紀錄
- SwiftData 儲存學習時段、分鐘數與心得
- AI 教練功能
  - 支援 Apple Foundation Models（裝置支援時）
  - 裝置不支援時使用內建的離線回覆
- 專注計時器
  - 可自訂 1～600 分鐘
- 學習日誌
  - 可記錄主題、分鐘數與心得
  - 單筆學習時間最高 600 分鐘
- 每週專注目標
  - 可設定小時與分鐘
  - 最高 140 小時
- Swift Charts 學習趨勢圖
- 連續學習天數統計
- 分享學習摘要
- TipKit 操作提示
- 中英文介面切換
- 自訂 App Icon 與 App 名稱「該讀一下書了」

## 使用技術

- SwiftUI
- SwiftData
- TipKit
- Swift Charts
- Apple Foundation Models
- Swift Package Manager（SPM）
- Swift Algorithms
- Swift Numerics

## 執行方式

1. 使用 Xcode 開啟 `Untitled Project.xcodeproj`
2. 選擇 iPhone Simulator 或實體 iPhone
3. 按下 Run（Command + R）
4. 第一次使用時點選「建立本機帳號」
5. 登入後即可新增學習時段或使用 AI 教練

## 專案主要檔案

- `Untitled Project/ContentView.swift`：主要畫面、登入、學習紀錄、AI 教練與計時器
- `Untitled Project/MyApp.swift`：App 入口與 SwiftData ModelContainer
- `Untitled Project/AppStrings.xcstrings`：多國語言字串
- `Untitled Project/Assets.xcassets`：顏色、App Icon 與圖片資產


