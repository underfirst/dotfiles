# ディレクトリ構造

プロジェクト全体の基本形は次のとおりとする.

```text
.
├── data/
│   ├── raw/                 # 外部から取得した未加工データ
│   ├── interim/             # 処理途中のデータ
│   ├── processed/           # 処理済みデータ
│   ├── samples/             # テストや動作確認に使う固定サンプル
│   └── templates/           # プロンプトやその他のテンプレート
├── docs/
├── logs/                    # loguru のログ出力先
├── src/
│   └── <package_name>/
│       ├── cli/
│       ├── configs/
│       ├── controllers/
│       ├── data/
│       ├── features/
│       ├── models/
│       └── utils/
├── tests/
│   └── <package_name>/
└── pyproject.toml
```

## `src/<package_name>`

- `cli/`: Typer などの CLI 定義と entrypoint. CLI 関数は引数を受け取り, controller を呼び出す最小限の処理だけを行う.
- `configs/`: 環境変数, 定数, プロジェクト内で共有する Path や設定値. 環境変数由来の値は `const.py` に集約する.
- `controllers/`: 複数 feature から利用する共通の処理. 例として LLM クライアントや文書生成器を置く.
- `data/`: 複数 feature から利用するデータ処理. データ専用の型や変換処理を置く.
- `features/`: 個別機能の実装. feature 内に `configs`, `controllers`, `data`, `utils` などを置く.
- `models/`: Pydantic model など, 複数箇所で共有するデータモデル.
- `utils/`: controllersや feature から利用する小さな汎用関数.

controllers, data, modelsを以下では機能実装モジュールと呼ぶ.
通常は機能実装モジュールはディレクトリを切っているものとする.

## `src/<package_name>` 以下の補足説明

src以下の一部モジュールについて補足な説明を以下に与える.

### `src/<package_name>/configs/`

const.pyとdatapath.pyを持つ.

環境変数や `.env` から読み込む値は, 各利用箇所で直接取得せず, `src/<package_name>/configs/const.py` に定数として集約する.
`.env` の読み込みと `os.environ` へのアクセスは `const.py` に限定し, 利用側は定数を import して使う.
`.env` の場所は `datapath.py` で定義した `ENV_PATH` を利用する.

```python
# src/<package_name>/configs/const.py
import os

from dotenv import load_dotenv

from <package_name>.configs.datapath import ENV_PATH

load_dotenv(ENV_PATH)

SOME_SECRET = os.environ.get("SOME_SECRET", "")
```

```python
# src/<package_name>/controllers/client.py
from <package_name>.configs.const import SOME_SECRET
```

- 秘密情報をソースコードへ直書きしない.
- `SOME_SECRET` のような任意設定は `os.environ.get("SOME_SECRET", "")` のように `const.py` でデフォルト値を定義する.
- 起動に必須な値は空文字をデフォルトにせず, `os.environ["SOME_SECRET"]` または明示的な検証で未設定をエラーにする.
- 同じ環境変数を複数モジュールで個別に読み込まない.
- 定数名は大文字の `UPPER_SNAKE_CASE` とする.
- `const.py` に読み込み処理を集約することで, 設定値の取得方法と利用箇所を分離する.

プロジェクト全体で使う Path は `src/<package_name>/configs/datapath.py` に `pathlib.Path` で定義する.
`PROJECT_ROOT`, `DATA_DIR`, `ENV_PATH` などをここへ置き, 他のモジュールで import して使う.
環境変数の値そのものは `datapath.py` へ置かず, `const.py` で読み込む.

### `src/<package_name>/cli/`

typerを使ってcliを定義する.
typerは以下のように簡単に関数を定義することでcliを実装できる.

```python
from typer import Typer
from path.to.some_command_operation import some_command_operation

app = Typer()

@app.command()
def some_command(...):
  some_command_operation(...)
```

`src/<package_name>/cli/main:app` にpackageのcliを集約する.
CLI の定義と機能本体を分離する.
`src/<package_name>/cli/main.py` で app の構築と sub-command の登録だけを行い,
詳細な処理は, `src/<package_name>/controllers/`や, `src/<package_name>/features/<feature_name>/` 以下の機能実装モジュールにに実装する.
また, commandが3つ以上の場合, コマンドごとに, `src/<package_name>/cli/<command_name>.py`にて, typerのappを作成し,
作成したコマンドを, `src/<package_name>/cli/main.py`にimportして, `app.add_typer(command_app)`のように紐付ける.

### `src/<package_name>/features/<feature_name>/`

`src/<package_name>/`直下の機能実装モジュールが複雑になった場合は, `src/<package_name>/features/<feature_name>/`以下に,
機能実装モジュールや, そのfeature専用の`configs/`, `utils/`を作成する.
例えば, `src/<package_name>/features/<feature_name>/controllers/<controller_name>.py` のようにディレクトリを分割する.
ただし, `src/<package_name>/features/<feature_name>/controllers/`以下の機能実装モジュールが小規模な場合は `features/<feature_name>/controllers.py` などのファイルで機能実装モジュールを作成してもよい.

feature 固有の処理を`src/<package_name>/`直下の機能実装モジュールなどから呼び出してはいけない.
また, feature固有の処理は, 別 feature から直接 import してはならない.
つまり, `src/<package_name>/features/features1/`以下のモジュールを, `src/<package_name>/features/features2/`内でimportしてはいけない.
feature間で共通化すべき処理は `src/<package_name>` 直下の機能実装モジュールに移す.


## `tests/<package_name>`

`src` と同じ相対構造を保つ.
`src/<package_name>/<path>/<module>.py` に対して, `tests/<package_name>/<path>/test_<module>.py` を作成する.

```text
src/<package_name>/controllers/chat_model.py
tests/<package_name>/controllers/test_chat_model.py

src/<package_name>/features/search/controllers/search_controller.py
tests/<package_name>/features/search/controllers/test_search_controller.py
```
