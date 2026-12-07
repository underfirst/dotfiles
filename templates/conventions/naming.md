# 命名規則

Pythonコードの実装に統一感を持たせるため, ファイルやクラス, メソッド, 関数, プロパティなどの命名は以下の規則に従う.

## 基本形

- ファイル, ディレクトリ, Python の module / package: `lower_snake_case`.
- クラス, 例外, enum: `UpperCamelCase`.
- 関数, メソッド, 引数, property, ローカル変数: `lower_snake_case`.
- 定数, 環境変数, shell の readonly variable: `UPPER_SNAKE_CASE`.
- Markdown, TOML, YAML, JSON の自作 key は `lower_snake_case` を基本とする.
- ただし, 外部ツールが要求する field 名, key 名, API 名は変更しない.
- 略語は小文字の単語として扱う: `http_client`, `llm_model`, `url`.
- collection は複数形, 真偽値は `is_`, `has_`, `can_`, `should_` で始める.
- ID は `item_id` / `item_ids`, text は `text` / `texts` のように, 単数・複数を返り値の形へ合わせる.

## 低水準処理と高水準処理

命名時は, まず処理の粒度を低水準または高水準に分類する.

低水準処理とは, 外部システム, ファイル, データ表現, 個別のデータ操作との境界を扱う処理である.
一つの明確な操作を担当し, 名前は実際に行う操作を表す.

```python
html = fetch_page(url)
document = parse_html(html)
text = extract_text(document)
text = normalize_text(text)
records = read_records(path)
train_records, valid_records = split_dataset(records)
```

高水準処理とは, 複数の低水準処理を組み合わせて, ある業務上の目的を達成する処理である.
内部の手順をすべて名前へ列挙せず, 最終的な目的を名前へ含める.

```python
def prepare_dataset(source_path: Path) -> Dataset:
    """データを読み込み, クリーニングと分割を行って学習用に準備する."""
    ...


def train_model(dataset: Dataset, config: TrainConfig) -> Model:
    """モデルを学習し, validation と checkpoint 保存まで行う."""
    ...


def evaluate_model(model: Model, dataset: Dataset) -> EvaluationReport:
    """モデルを複数の指標で評価し, レポートを返す."""
    ...
```

`process`, `handle`, `get_result`, `do_task` のような名前は, 高水準処理であっても避ける.
`prepare_dataset`, `train_model`, `evaluate_model` のように業務上の目的を具体化する.

低水準処理を高水準関数へまとめること自体は問題ない.
ただし, 高水準関数の内部では低水準処理を標準語彙で命名し, 責務を分ける.

## クラスとメソッド

クラス名は所有する状態, 依存性, 概念を表し, メソッド名はその対象への操作を表す.
クラス名で明らかな対象をメソッド名へ繰り返さない.

```python
def train_model(dataset: Dataset, config: TrainConfig) -> Model:
    ...


class ModelTrainer:
    def train(self, dataset: Dataset) -> Model:
        ...


class ModelEvaluator:
    def evaluate(self, dataset: Dataset) -> EvaluationReport:
        ...
```

関数では対象語を含める: `train_model`, `parse_html`, `crawl_site`.
クラスの method では対象語を省略する: `ModelTrainer.train`, `PageParser.parse`, `WebCrawler.crawl`.
`ModelTrainer.train_model` や `WebCrawler.crawl_web` のような重複は避ける.

状態を持たない処理は関数, 設定・外部 client・model・cache を保持する処理はクラスとする.
`Reader`, `Parser`, `Loader`, `Client`, `Dataset`, `Trainer`, `Evaluator`, `Retriever` は, 状態や依存性を持つクラスの接尾辞に限る.

## 引数と property

- 引数は型ではなく役割を表す: `url`, `html`, `records`, `features`, `labels`, `model`, `dataset`.
- `input`, `output`, `data`, `result`, `value` は具体化できない adapter 境界だけで使う.
- property は値や状態, action は method とする. `model.is_ready` はよいが, `model.load()` を property にしない.

## 命名時の確認手順

1. 低水準の境界処理か, 高水準の業務処理かを決める.
2. 返り値がデータか, 状態変更か, 実行結果かを決める.
3. 上の標準語彙から動詞を一つ選ぶ.
4. 関数なら対象語を追加し, class method なら class 名との重複を削る.
5. `process`, `get_result`, `do_inference` のような曖昧語を, `prepare_dataset`, `evaluate_model`, `infer_batch` などへ具体化できないか確認する.
