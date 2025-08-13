# SimpleBank

シンプルな銀行機能を提供するEthereumスマートコントラクトです。入金、出金、残高照会の基本的な機能を実装しています。

## 機能

- **入金 (deposit)**: ETHを受け取り、ユーザーの残高に追加
- **出金 (withdraw)**: 指定した金額をユーザーの残高から引き出し
- **残高照会 (getBalance)**: 指定したユーザーの残高を確認

## 技術仕様

- **Solidity**: ^0.8.13
- **フレームワーク**: Foundry
- **テスト**: Forge標準テストフレームワーク
- **ガス最適化**: CEIパターン（Checks-Effects-Interactions）を実装

## セキュリティ機能

- 入金時の0 ETHチェック
- 出金時の残高不足チェック
- 外部呼び出しの失敗処理
- イベントログによる取引追跡

## セットアップ

### 前提条件

- [Foundry](https://getfoundry.sh/) がインストールされていること

### インストール

```bash
# リポジトリをクローン
git clone <repository-url>
cd simple-bank

# 依存関係をインストール
forge install

# 環境変数ファイルを設定
cp .env.template .env
# .envファイルを編集して必要な値を設定
```

### 環境変数の設定

`.env`ファイルに以下の値を設定してください：

```bash
# Sepoliaテストネット用
SEPOLIA_RPC_URL=your_sepolia_rpc_url
PRIVATE_KEY=your_private_key
ETHERSCAN_API_KEY=your_etherscan_api_key

# デプロイ済みコントラクトのアドレス（デプロイ後に設定）
SIMPLEBANK_ADDRESS=deployed_contract_address

# 送金・出金するウォレットのアドレス
ETH_FROM=your_own_account_address
```

## 使用方法

### ビルド

```bash
forge build
```

### テスト

```bash
# 全テストを実行
forge test

# 特定のテストを実行
forge test --match-test test_DepositAndWithdraw

# ガス使用量の詳細表示
forge test --gas-report
```

### デプロイ

```bash
# Sepoliaテストネットにデプロイ
make deploy

# コントラクトの検証
make verify
```

### コントラクトとの対話

```bash
# 入金（0.01 ETH）
make deposit

# 出金
make withdraw

# 残高確認
make balance

# 現在の設定確認
make whoami
```

## Makefileコマンド

| コマンド | 説明 |
|---------|------|
| `make deploy` | コントラクトをデプロイ |
| `make verify` | Etherscanでコントラクトを検証 |
| `make deposit` | 指定した金額を入金 |
| `make withdraw` | 指定した金額を出金 |
| `make balance` | 現在の残高を確認 |
| `make code` | コントラクトコードとサイズを確認 |
| `make whoami` | 現在の設定値を表示 |

## テスト

プロジェクトには包括的なテストスイートが含まれています：

- **正常系テスト**: 入金・出金の基本動作
- **失敗系テスト**: エラーケースの処理
- **ファジングテスト**: 様々な入力値での動作確認

テストを実行するには：

```bash
forge test
```

## ガス最適化

コントラクトは以下のガス最適化を実装しています：

- CEIパターンの使用
- 効率的なストレージアクセス
- 最小限の外部呼び出し

## ライセンス

このプロジェクトは[MITライセンス](./LICENSE)の下で公開されています。
