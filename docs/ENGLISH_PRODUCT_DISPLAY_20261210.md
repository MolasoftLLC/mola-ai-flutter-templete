# English product and analysis display

Product detail UI literals, taste chart labels, provenance/analysis status, community review controls, record/share actions, related-product lists, comparisons and menu candidate controls now use Japanese/English localization resources. Product names and personal/community text retain their original identity/content.

`SakeOverview` keeps canonical `sake` separate from the API's optional English `localizedSake`. The latter is used only for display; saving/syncing records uses canonical data. Older servers' existing English analysis text also remains usable without allowing it to replace identity, specifications or profile axes. Changing locale on an already open detail page refetches the overview and ignores stale responses. Pending text translations continue polling even if the numeric taste profile is already ready.

Requires API PR https://github.com/MolasoftLLC/molasoft-ai-central/pull/83 for newly translated public master text. No production deployment, App Store upload or database change was performed.

Validation:
- Targeted localization/model/menu tests: 19/19 pass.
- Real detail-screen English/locale-change/polling tests: 2/2 pass, including canonical preservation and no English layout overflow.
- Full detail test file: 34 pass, 7 fail. The same seven tests fail on untouched main `f83770c` (32 pass, 7 fail); they concern draft/editor/legacy share actions and existing fixtures. No skips added.
- `flutter analyze`: 448 existing diagnostics, zero errors and no additional diagnostics versus untouched main (449). The project-wide analysis is not clean.
- `git diff --check` passes.

Existing failing test names:
- ラベル詳細解析中に回答し、完了しても下書きを保持する
- 評価カードは写真だけ・チャートだけならメディア領域を全幅で使う
- 公開評価の感想入力中に別の項目をタップするとキーボードを閉じる
- 取得失敗時は一覧情報を残して再試行できる
- AI候補の解決後は取得済みのIDと画像で保存・お気に入りを操作できる
- 未ログインでは詳細からのタイムライン共有を開始しない
- 未保存酒を同期して確認後に公開し、編集・停止・失敗を重複なしで扱う

[English widget rendering](qa/english-product-detail-20261210.png) uses a synthetic product and a test font override to inspect translated headings, description, axes and empty review state. Test icon/floating-layer glyphs are not representative of the release app. Physical-device and production translation-provider verification remain release QA.
