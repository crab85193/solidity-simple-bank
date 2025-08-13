// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/SimpleBank.sol";

contract SimpleBankTest is Test {
    SimpleBank bank;
    address alice = address(0xA11CE);
    address bob   = address(0xB0B);

    function setUp() public {
        bank = new SimpleBank();
        // テスト用に残高を配る（EOAのETHを用意）
        vm.deal(alice, 1 ether);
        vm.deal(bob,   1 ether);
    }

    /// 正常系: deposit → withdraw が動く
    function test_DepositAndWithdraw() public {
        // alice が 0.4 ETH deposit
        vm.prank(alice);
        bank.deposit{value: 0.4 ether}();
        assertEq(bank.getBalance(alice), 0.4 ether);

        // イベント検証（Withdraw が正しく出る）
        vm.expectEmit(true, true, false, true);
        emit SimpleBank.Withdraw(alice, 0.1 ether);

        // alice が 0.1 ETH 引き出し
        vm.prank(alice);
        bank.withdraw(0.1 ether);

        assertEq(bank.getBalance(alice), 0.3 ether);
    }

    /// 失敗系: 0 ETH deposit はリバート
    function test_Revert_DepositZero() public {
        vm.prank(alice);
        vm.expectRevert(bytes("no value"));
        bank.deposit{value: 0}();
    }

    /// 失敗系: 残高不足で withdraw はリバート
    function test_Revert_Insufficient() public {
        // まだ預けていない alice が引き出そうとする
        vm.prank(alice);
        vm.expectRevert(bytes("insufficient"));
        bank.withdraw(0.1 ether);
    }

    /// 性質テスト（軽め）: 任意の額 x を入金 → 残高が x
    /// forge の fuzz は uint256 を色々な値で流してくれる
    function testFuzz_DepositMatchesBalance(uint96 amount) public {
        vm.assume(amount > 0 && amount <= 1 ether); // 実行可能な範囲に絞る
        vm.deal(bob, 1 ether);

        vm.prank(bob);
        bank.deposit{value: uint256(amount)}();

        assertEq(bank.getBalance(bob), uint256(amount));
    }
}
