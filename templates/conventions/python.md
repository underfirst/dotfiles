# Python 実装規約

## 型ヒント

すべての関数とメソッドの引数, 返り値に型ヒントを付ける.
Python 3.11 以降の組み込みジェネリックと union 構文を使い, 古い `typing.List`, `typing.Dict`, `typing.Optional` は使わない.

```python
def collect_names(values: list[str], prefix: str | None = None) -> list[str]:
    ...
```

## import

import はファイル先頭にまとめ, 標準ライブラリ, 外部ライブラリ, 自プロジェクトの順に並べる.
import を関数内に置かない.
ただし, 循環 import を避けるための明確な理由がある場合は, その理由をコメントまたは設計で説明する.

## docstring

全ての関数, メソッド, クラス, モジュールに必ず docstring を付ける.
関数とメソッドの docstring は Google docstring style とし, 日本語で記述する.
日本語の表記は, `principles.md` のルールに従う.

- 引数がある場合は `Args:` に引数名と説明を書く.
- 返り値がある場合は `Returns:` に内容を書く.
- 例外を仕様として公開する場合は `Raises:` に書く.
- `None` を返す単純な手続きでは, `Returns:` を省略してよい.

```python
def safe_name(value: str) -> str:
    """ファイル名として安全な文字列に変換する.

    Args:
        value: ファイル名へ変換する文字列.

    Returns:
        ファイル名として利用できる文字列.
    """
```

## ロギング

ロギングには Python 標準の `logging` ではなく, `loguru` の `logger` を使う.
モジュールごとに次のように import し, `logger.info`, `logger.warning`, `logger.error` などを利用する.

```python
from loguru import logger


def process() -> None:
    """処理を実行する."""
    try:
        ...
    except Exception as error:
        logger.warning(f"処理に失敗しました: {error}")
```

ロガーの初期設定や出力先の変更が必要な場合は, アプリケーションの entrypoint など一箇所で行う.

## 利用推奨ライブラリ

- cli定義にはargparseではなくtyperを用いる.
- loggerとしてはloggingではなくloguru.loggerを用いる.
- 実行が長そうなループにはtqdm.auto.tqdm()を積極的に用いる. tqdmにはdescriptionを必ず書く.
- 型定義にはpydanticを用いる. property定義では, AnnotatedとFieldを積極的に用いる.
