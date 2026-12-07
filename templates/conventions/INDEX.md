# プロジェクト規約

このディレクトリには, Python プロジェクト向けの共通規約を分割して置く.
人と coding agent は作業を始めるときにこの index を読み, 対象に関係する章を参照する.

## Agent 向けの読み方

1. まず `INDEX.md` と `principles.md` を読む.
2. Python の構成に関わる変更では `project-structure.md` を読む.
3. Python の実装では `python.md` を読む.
4. テストを追加・変更するときは `testing.md` を読む.
5. 名前を追加・変更するときは `naming.md` を読み, 動詞選びに迷ったら `naming-vocabulary.md` を参照する.
6. 複数の章が関係する場合は, それぞれを読む.

この規約は既存プロジェクトの設計や明示された要件より優先されるものではない.
Python 以外のコードには, 適用できる共通方針だけを使う.
既存の変更を保ち, この規約への形式的な適合だけを目的に無関係な構成変更を行わない.

## 章一覧

- [`principles.md`](principles.md): 共通方針と日本語の表記ルール.
- [`project-structure.md`](project-structure.md): Python パッケージと feature の構成.
- [`python.md`](python.md): 型, import, docstring, logging と利用ライブラリ.
- [`testing.md`](testing.md): サンプルデータ, テスト方針, 検証コマンド.
- [`naming.md`](naming.md): 命名の基本形, 関数とクラスの粒度.
- [`naming-vocabulary.md`](naming-vocabulary.md): 用途別の標準動詞.
