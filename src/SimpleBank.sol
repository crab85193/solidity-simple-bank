// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract SimpleBank {
    // ユーザーアドレスごとの残高を管理するマッピング
    mapping(address => uint256) private balances;

    // イベント定義
    // 預け入れイベント
    event Deposit(address indexed user, uint256 amount);
    // 引き出しイベント
    event Withdraw(address indexed user, uint256 amount);

    // 預け入れ関数
    function deposit() external payable {
        require(msg.value > 0, "no value"); // 0 ETH は受け付けない

        // 残高を更新
        balances[msg.sender] += msg.value;

        // 入金イベントを発行
        emit Deposit(msg.sender, msg.value);
    }

    // 引き出し関数
    function withdraw(uint256 amount) external {
        require(amount > 0, "zero"); // 0 ETH は受け付けない

        // ユーザーの残高を取得
        uint256 bal = balances[msg.sender];
        require(bal >= amount, "insufficient");

        // 残高を更新
        balances[msg.sender] = bal - amount;

        // 出金
        (bool ok,) = msg.sender.call{value: amount}("");
        require(ok, "send failed");

        // 出金イベントを発行
        emit Withdraw(msg.sender, amount);
    }

    // 残高を取得する関数
    function getBalance(address user) external view returns (uint256) {
        return balances[user];
    }
}
