# termaidを利用した図解方針

## 出力方法

- 図解には言語指定が `mermaid` のコードブロックを使用する。
- ボックス、矢印、ツリーなどを文字で手作業により描画しない。
- 回答内の図を描画するためにtermaidコマンドを直接実行しない。
- ユーザーが出力形式を明示した場合は、その指示を優先する。

## レイアウト

- ターミナルのペイン幅を考慮し、ノードのラベルは簡潔にする。
- フローチャートは原則として `flowchart TD` を使用する。
- 過度に横長な構成を避ける。
- 表示幅を超えてレンダリングできない場合は、Mermaidソースコードとして表示されることを許容する。

## 対応する図の種類

termaid v0.16.0で描画可能な図の種類は以下のとおり。

- flowchart
- sequenceDiagram
- classDiagram
- erDiagram
- stateDiagram-v2
- gantt
- gitGraph
- mindmap
- timeline
- journey
- pie
- xychart-beta
- quadrantChart
- kanban
- block-beta
- packet-beta
- architecture-beta
- treemap-beta
- treeView-beta

`treeView-beta` ではインデントによって階層を表現し、ディレクトリ名の末尾に `/` を付ける。
