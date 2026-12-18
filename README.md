# Blackjack Counting

iPhoneでHi-Loの値と暗算を練習するアプリです。起動すると1問目が始まります。日本語と英語に対応し、アカウントや通信なしで練習できます。

<p>
  <img src="Store/ja/screenshots/01-single.png" width="31%" alt="1枚のカードの値を選ぶ練習">
  <img src="Store/ja/screenshots/02-pair.png" width="31%" alt="2枚の値を足す練習">
  <img src="Store/ja/screenshots/03-breakdown.png" width="31%" alt="連続練習の途中の合計と解答">
</p>

[App Store](https://apps.apple.com/jp/app/id1544949227) · [サポート](https://tomokisun.github.io/BlackjackCounting/) · [プライバシーポリシー](https://tomokisun.github.io/BlackjackCounting/PrivacyPolicy) · [日本語の操作動画](Store/ja/Counting.mp4) · [English preview](Store/en-US/Counting.mp4)

## 練習

- **1枚**で2〜6は＋1、7〜9は0、10・J・Q・K・Aは−1と覚えます。電球で回答のヒントを隠せます。
- **2枚**では同時に配られた札の値を足します。最初はQと4で、合計は0です。
- **連続**では毎問0から始めて5枚か10枚の合計を答えます。自分でめくるか、0.8秒または1.5秒間隔で自動送りにできます。解答後はそれぞれの値と途中の合計を確認できます。
- **覚え方**には早見表と3枚の計算例があります。カードをタップするとその時点の合計が変わります。
- **練習記録**には正答率、回答数、セット内の最高連続正解数、最近7日間の回答数を表示します。復習も成績に含まれます。間違えた問題はモードごとに30問まで残し、同じ数字の並びに正解したらリストから外します。

設定で1セットを5・10・20問から選べます。長さの変更は次のセットから反映されます。モードを変えても中断した問題は残ります。前のバージョンの手動カウンターを終了し、出題されたカードだけで計算する練習方式に変更しました。実戦の入力、賭け、賞品はありません。

## 開発と確認

iOS 16以降のiPhoneに対応しています。Xcode 27.3とXcodeGen 2.46.0で確認しています。SwiftPMの外部依存はありません。通常は BlackjackCounting.xcodeproj を開いて BlackjackCounting スキームを選びます。ターゲットやアプリのソースファイルを変更する場合は project.yml を更新してプロジェクトを再生成します。

~~~sh
xcodegen generate
swift test --package-path Package
xcrun swift-format lint --recursive --strict Package/Sources Package/Tests Multiplatform UITests Tools Package/Package.swift
~~~

- [CountingCore](Package/README.md) に出題、解答、復習と保存形式をまとめています。
- [Multiplatform](Multiplatform) はSwiftUIの画面と端末への保存処理です。練習記録はApplication Support内の counting-v1.plist にアトミックに書き込みます。FirebaseとGoogleService-Info.plistは不要です。
- [TrainingUITests](UITests/TrainingUITests.swift) は画面遷移、保存・再開、削除、文字サイズ、横向き、日英の画面撮影を検証します。UIテストのターゲットはXCTestの要件に合わせてiOS 17以降です。保存のテストには専用ファイルを使います。
- [AppIcon.swift](Tools/AppIcon.swift) は新アイコンの生成元です。ルートで swift Tools/AppIcon.swift を実行すると同じデザインを描き直せます。

「視差効果を減らす」に従って配札アニメーションを抑えます。VoiceOver使用中は自動送りを止めます。振動の感触の確認には実機が必要です。

## 配布

[App Store Connect](https://appstoreconnect.apple.com/apps/1544949227) · [TestFlight](https://appstoreconnect.apple.com/apps/1544949227/testflight/ios) · [ストア素材と再生成手順](Store/README.md) · [以前の解析画面](https://lookerstudio.google.com/reporting/d6920026-6560-4eea-90ba-a84ca1c955a3)

提出バージョンは2026.12.19、ビルドは15です。公開は承認後の手動リリースです。最新の処理状況は次のコマンドで確認できます。

~~~sh
asc status --app 1544949227
~~~
