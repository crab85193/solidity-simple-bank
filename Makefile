# ---- settings -------------------------------------------------
SHELL := /bin/bash

export PATH := $(HOME)/.foundry/bin:/opt/homebrew/bin:/usr/local/bin:$(PATH)

# .env があれば読み込む（無ければ無視）
ifneq ("$(wildcard .env)","")
include .env      # KEY=VALUE 行をそのまま変数として取り込む
export            # 取り込んだ変数をサブコマンドにも渡す
endif

# 任意に上書きできる可変パラメタ（?= は「未指定なら」）
## デプロイ済みコントラクト（.envがあれば使う）
ADDR        ?= $(SIMPLEBANK_ADDRESS)
## 送信者（未指定なら .env/環境の ETH_FROM）
ME          ?= $(ETH_FROM)
## 入金額 (ETH)
AMOUNT_ETH  ?= 0.01
## 入金額 (wei)
AMOUNT_WEI = $(shell cast to-unit "$(AMOUNT_ETH) ether" wei 2>/dev/null)

# 必須系 (.env 推奨): SEPOLIA_RPC_URL, PRIVATE_KEY, ETHERSCAN_API_KEY
# --------------------------------------------------------------

.PHONY: help deploy verify deposit withdraw balance code whoami

help:
	@echo "Targets:"
	@echo "  deploy          - デプロイ (forge create --broadcast)"
	@echo "  verify          - 検証 (forge verify-contract)"
	@echo "  deposit         - 入金: deposit() に --value $(AMOUNT_ETH)ETH"
	@echo "  withdraw        - 出金: withdraw(AMOUNT_WEI)  (今は $(AMOUNT_WEI) wei)"
	@echo "  balance         - 残高確認: getBalance(ME)"
	@echo "  code            - コントラクトコード/サイズ確認"
	@echo "  whoami          - 変数の現在値を表示"

deploy:
	forge create src/SimpleBank.sol:SimpleBank \
	  --rpc-url      "$(SEPOLIA_RPC_URL)" \
	  --private-key  "$(PRIVATE_KEY)" \
	  --broadcast

verify:
	forge verify-contract \
	  --chain sepolia \
	  --etherscan-api-key "$(ETHERSCAN_API_KEY)" \
	  "$(ADDR)" src/SimpleBank.sol:SimpleBank

deposit:
	cast send "$(ADDR)" "deposit()" \
	  --value "$(AMOUNT_ETH)ether" \
	  --rpc-url     "$(SEPOLIA_RPC_URL)" \
	  --private-key "$(PRIVATE_KEY)"

# withdraw は wei 単位。AMOUNT_WEI を直接指定してもOK: `make withdraw AMOUNT_WEI=1000000000000000`
withdraw:
	cast send "$(ADDR)" "withdraw(uint256)" "$(AMOUNT_WEI)" \
	  --rpc-url     "$(SEPOLIA_RPC_URL)" \
	  --private-key "$(PRIVATE_KEY)"

balance:
	VAL=$$(cast call "$(ADDR)" "getBalance(address)" "$(ME)" --rpc-url "$(SEPOLIA_RPC_URL)" \
	      | xargs -I{} cast to-unit {} ether); \
	printf "Balance (ETH): %s ETH\n" "$$VAL"

code:
	cast codesize "$(ADDR)" --rpc-url "$(SEPOLIA_RPC_URL)"; \
	cast code     "$(ADDR)" --rpc-url "$(SEPOLIA_RPC_URL)" | head -c 66; echo ...

whoami:
	@echo "ADDR=$(ADDR)"
	@echo "ME=$(ME)"
	@echo "AMOUNT_ETH=$(AMOUNT_ETH)"
	@echo "AMOUNT_WEI=$(AMOUNT_WEI)"