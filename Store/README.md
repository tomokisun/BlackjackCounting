# ストア素材

ローカルで [index.html](index.html) を開くと、日英のアイコン、動画と6枚のスクリーンショットをまとめて確認できます。各言語のフォルダにはアプリ名、サブタイトル、説明、キーワード、プロモーション文、更新内容、TestFlight用のテスト項目もあります。

| 言語 | プレビュー | スクリーンショット |
| --- | --- | --- |
| 日本語 | [28.8秒](ja/Counting.mp4) | [全6枚](ja/screenshots) |
| English | [28.8 seconds](en-US/Counting.mp4) | [6 screenshots](en-US/screenshots) |

## ページの構成

英語版のアプリ名を維持し、日本語名と各言語のサブタイトルを加えています。練習に対応する語を使い、実戦や利益を連想させる表現は避けています。ストアのカテゴリは教育とエンターテインメントです。Appleの[審査ガイドライン5.3.4](https://developer.apple.com/app-store/review/guidelines/#gaming-gambling-and-lotteries)を踏まえ、自由入力によるカウンターはありません。

最初の3枚で1枚の読み方、2枚の相殺、連続練習後の答え合わせを見せます。続く3枚では早見表、解き直し、練習記録を紹介します。数値はシミュレータで実際に問題を解いたときのものです。

## 画像と動画の作り方

iPhone 17 Pro Maxのシミュレータを縦向き、標準の文字サイズに設定し、UIテストの testEnglishStore と testJapaneseStore を実行します。両方の結果を保存したxcresultを使い、プロジェクトのルートで以下を実行します。jqとXcodeのコマンドラインツールが必要です。

~~~sh
Tools/ExtractScreenshots.sh .work/Tests.xcresult .work/Raw
asc screenshots validate --path Store/ja/screenshots --device-type IPHONE_67
asc screenshots validate --path Store/en-US/screenshots --device-type IPHONE_67
~~~

画像は [StoreGallery.swift](../Tools/StoreGallery.swift) が実際の画面と見出しを組み合わせて作成します。解像度は1320×2868、透過なしです。Appleの[スクリーンショット仕様](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/)に合わせています。

動画は testPreviewEnglish と testPreviewJapanese の操作をシミュレータで録画し、起動部分を除いて採点が読めるように静止時間を調整しました。音楽はプレビュー用に制作したインストゥルメンタルです。アプリ内では音楽は流れません。各28.8秒、886×1920、H.264 High 4.0、30fps、AACステレオ、48kHzです。ポスターは開始1秒の位置です。[Appleのプレビュー仕様](https://developer.apple.com/help/app-store-connect/reference/app-information/app-preview-specifications/)も参照してください。

## 提出対象

[提出記録](submission-2026.12.19-15.json) は2026年12月19日 03時30分（日本時間）の受付時点のものです。提出時の検証はエラー0件、警告3件でした。警告はすべて、提出に含めていない既存の定期購入商品に関するものです。

審査用の説明は [review-notes.txt](review-notes.txt)、プライバシー申告は [privacy.json](privacy.json) にあります。旧ビルド14は対象端末を修正する前のものです。iPhone専用のビルド15を使用します。既存の未完成の定期購入商品には変更を加えていません。審査対象はアプリ本体のみです。

アーカイブ、IPA、署名情報、利用統計、審査連絡先を含みうる出力はGit管理外の .work に保存します。docs はGitHub Pagesで公開するサポートとプライバシー用です。
