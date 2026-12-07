# Herdr の設定管理

`config.toml` は共通設定です。Herdr の TOML には OS ごとの条件分岐がないため、セットアップ時に OS 別のキー設定ファイルを追加します。

- `keys.macos.toml`: macOS 用の Command キーショートカット
- `keys.linux.toml`: Linux 用の Ctrl+Alt ショートカット（Gitview を含む）
- `keys.windows.toml`: Windows 用の Ctrl+Alt ショートカット（Reviewr）

Unix 系ではリポジトリの `setup.sh` から設定します。Windows をネイティブ利用する場合は、このディレクトリにある `setup-windows.ps1` を PowerShell で実行してください。どちらのセットアップも、`plugins.txt` に登録した未導入プラグインをインストールし、Herdr 本体に同梱された skill を `herdr --skill` から取得して Copilot と共有 skill ディレクトリに配置します。既存の同名ファイルがある場合は、初回の管理対象化の前にバックアップします。

マウスで選択したテキストを clipboard にコピーする `ui.copy_on_select = true` と、コピー通知を有効にしています。Herdr の copy mode は `prefix+[` です。

SSH 接続中は Herdr が OSC 52 で接続元の clipboard に書き込みます。接続元のターミナルと途中の multiplexer が OSC 52 の書き込みを通す必要があります。この経路はリモート側 Herdr の TOML だけでは制御できません。

WSL2/WSLg では、マウス選択後にコピー通知が出ても clipboard が更新されない報告があります。設定だけで直らない場合は、Windows Terminal など OSC 52 対応端末で `prefix+[` の copy mode を試してください。WSLg のマウス選択コピーには [Herdr 側の未解決報告](https://github.com/herdrdev/herdr/issues/4341)もあります。
