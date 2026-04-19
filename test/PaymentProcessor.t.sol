// SPDX-License-Identifier: UNLICENSED
pragma solidity >=0.8.29 <0.9.0;

import {Test} from "forge-std/Test.sol";
import {PaymentProcessor} from "../src/PaymentProcessor.sol";

contract DepositCaller {
    function callDeposit(PaymentProcessor pp) external payable {
        pp.deposit{value: msg.value}();
    }
}

contract PaymentProcessorTest is Test {
    PaymentProcessor public pp;
    address public user;
    function setUp() public {
        user = makeAddr("user");
        pp = new PaymentProcessor();
    }

    function test_Deposit() public {
        vm.deal(user, 5 ether);
        vm.startPrank(user, user);
        pp.deposit{value: 1 ether}();
        vm.stopPrank();

        assertEq(pp.balanceOf(user), 1 ether);
        assertEq(pp.totalDeposits(), 1 ether);
        assertEq(address(pp).balance, 1 ether);
    }

    function test_Withdraw() public {
        vm.deal(user, 5 ether);
        vm.startPrank(user, user);
        pp.deposit{value: 2 ether}();
        vm.stopPrank();

        vm.prank(user);
        pp.withdraw(1 ether);

        assertEq(pp.balanceOf(user), 1 ether);
        assertEq(pp.totalDeposits(), 1 ether);
        assertEq(address(pp).balance, 1 ether);
        
        // 5 - 2 + 1
        assertEq(user.balance, 4 ether); 
    }

    function test_Withdraw_ExceedBalance_Revert() public {
        vm.prank(user);
        vm.expectRevert("Insufficient balance");
        pp.withdraw(1 ether);
    }

    function test_CannotWithdrawZero() public {
        vm.prank(user);
        vm.expectRevert("Amount must be greater than 0");
        pp.withdraw(0);
    }

    function test_CannotDepositZero() public {
        vm.deal(user, 1 ether);
        vm.startPrank(user, user);
        vm.expectRevert("Amount must be greater than 0");
        pp.deposit{value: 0}();
        vm.stopPrank();
    }

    function test_Deposit_MustBeEOA() public {
        DepositCaller caller = new DepositCaller();
        vm.deal(address(this), 1 ether);

        vm.expectRevert("Only EOA can deposit");
        caller.callDeposit{value: 1 ether}(pp);
    }

    function test_BalancesAreIsolated() public {
        address user2 = makeAddr("user2");

        vm.deal(user, 5 ether);
        vm.startPrank(user, user);
        pp.deposit{value: 2 ether}();
        vm.stopPrank();

        vm.deal(user2, 5 ether);
        vm.startPrank(user2, user2);
        pp.deposit{value: 1 ether}();
        vm.stopPrank();

        assertEq(pp.balanceOf(user), 2 ether);
        assertEq(pp.balanceOf(user2), 1 ether);

        vm.prank(user2);
        vm.expectRevert("Insufficient balance");
        pp.withdraw(2 ether);

        assertEq(pp.balanceOf(user), 2 ether);
        assertEq(pp.balanceOf(user2), 1 ether);
    }
}

