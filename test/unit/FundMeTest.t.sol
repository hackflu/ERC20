// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

import {Test, console} from "forge-std/Test.sol";
import {ERC20} from "../../src/ERC20.sol";

contract ERC20Test is Test {
    ERC20 public token;
    address USER = makeAddr("user");
    address TO = makeAddr("toAddress");

    function setUp() public {
        token = new ERC20("TestToken", "TT");
    }

    function testMintRequiresPayment() public {
        vm.expectRevert("Pay at least 1 ETH to mint");
        token.mint{value: 0}(1000);
    }

    function testAnyoneCanMint() public {
        vm.deal(USER, 2 ether);
        vm.prank(USER);
        bool status = token.mint{value: 1 ether}(500);
        assertTrue(status);
        assertEq(token.balanceOf(USER), 500);
        assertEq(token.totalSupply(), 500);
    }

    function testTransferTokens() public {
        vm.deal(USER, 2 ether);
        vm.prank(USER);
        token.mint{value: 1 ether}(1000);

        vm.startPrank(USER);
        bool status = token.transfer(TO, 400);
        vm.stopPrank();

        assertTrue(status);
        assertEq(token.balanceOf(USER), 600);
        assertEq(token.balanceOf(TO), 400);
    }

    function testTransferFailsIfInsufficientBalance() public {
        vm.deal(USER, 1 ether);
        vm.prank(USER);
        token.mint{value: 1 ether}(100);

        vm.startPrank(USER);
        vm.expectRevert(); // default revert for underflow
        token.transfer(TO, 200);
        vm.stopPrank();
    }

    function testApproveAndTransferFrom() public {
        vm.deal(USER, 2 ether);
        vm.prank(USER);
        token.mint{value: 1 ether}(500);

        vm.startPrank(USER);
        token.approve(TO, 300);
        vm.stopPrank();

        vm.startPrank(TO);
        bool status = token.transferFrom(USER, TO, 200);
        vm.stopPrank();

        assertTrue(status);
        assertEq(token.balanceOf(USER), 300);
        assertEq(token.balanceOf(TO), 200);
        assertEq(token.getAllowance(USER, TO), 100);
    }

    function testTransferFromFailsIfAllowanceExceeded() public {
        vm.deal(USER, 2 ether);
        vm.prank(USER);
        token.mint{value: 1 ether}(500);

        vm.startPrank(USER);
        token.approve(TO, 200);
        vm.stopPrank();

        vm.startPrank(TO);
        vm.expectRevert("Allowance exceeded");
        token.transferFrom(USER, TO, 300);
        vm.stopPrank();
    }

}
