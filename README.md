# ruby_wasm_docs_collector

`ruby/ruby.wasm` の RBS / README / docs / js-gem README を収集して、`ruby-knowledge-db` の `memories` テーブルに投入するための in-project collector gem。

## 収集対象

- `sig/**/*.rbs` — RBS 型定義
- `README.md` — ルート README
- `docs/*.md` — docs ディレクトリ配下の guide 群
- `packages/gems/js/README.md` — ruby.wasm の js gem README

npm パッケージ README 群 (`packages/npm-packages/*/README.md`) や `ext/`, `CONTRIBUTING.md` 等は対象外。

## 前提

- `~/dev/src/github.com/ruby/ruby.wasm` をローカルに clone 済みであること (`ghq get ruby/ruby.wasm`)
- リポジトリの最新化はユーザーが手動で `git pull` する運用 (rurema / picoruby-docs と同じ方針)

## 使い方

`ruby-knowledge-db` の `Rakefile` から呼ばれる。直接 CLI からは実行しない。

```ruby
collector = RubyWasmDocsCollector::Collector.new('repo_path' => '~/dev/src/github.com/ruby/ruby.wasm')
records = collector.collect   # [{content, source}, ...]
```

## source 値の命名

| ファイル種別 | source 値 |
|---|---|
| `sig/**/*.rbs` | `ruby/ruby.wasm:docs/sig/<rel without .rbs>` |
| ルート `README.md` | `ruby/ruby.wasm:docs/readme` |
| `docs/<name>.md` | `ruby/ruby.wasm:docs/<name>` |
| `packages/gems/js/README.md` | `ruby/ruby.wasm:docs/js-gem` |

## テスト

```bash
bundle install
bundle exec rake test
```
