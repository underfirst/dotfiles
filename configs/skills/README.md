# 共有 Agent Skills

複数の coding agent で共通利用する skill をこのディレクトリに置く.
各 skill は専用のディレクトリを作り, その中に `SKILL.md` を配置する.

## インストール

dotfiles の `setup.sh` と Windows 用 Herdr セットアップは, `skills` CLI を使い,
マシン上で検出された対応 agent の global skill directory へまとめてインストールする.

手動で導入する場合は dotfiles のルートから次を実行する.

```sh
npx skills add ./configs/skills --global --all
```

Copilot CLI 専用の skill は `configs/copilot/skills/` で管理する.
Herdr が同梱する skill は, インストール済み Herdr 本体から取得する.
