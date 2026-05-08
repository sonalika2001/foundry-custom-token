// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {DeployOurToken} from "../script/DeployOurToken.s.sol";
import {OurToken} from "../src/OurToken.sol";

contract OurTokenTest is Test{
    OurToken public ourToken;
    DeployOurToken public deployer;
    address bob = makeAddr("bob");
    address lisa = makeAddr("lisa");

    function setUp() public {
        deployer = new DeployOurToken();
        ourToken = deployer.run();
        vm.prank(msg.sender);
        ourToken.transfer(lisa,100 ether);
    }


    function testLisaBalance() public {
        assertEq(ourToken.balanceOf(lisa), 100 ether);
    }

// what does test allowances do ? 
// Allowances in ERC20 tokens allow a token holder to authorize another address (the spender) to spend a certain amount of tokens on their behalf. This is typically done using the approve and transferFrom functions. The testAllowances function would likely test the functionality of these functions to ensure that allowances are set correctly and that the transferFrom function works as expected when an allowance is in place.
    function testAllowances() public {
        uint256 initialAllowance = 10 ether;
        //lisa approves bob to spend on her behalf
        vm.prank(lisa);
        ourToken.approve(bob, initialAllowance);

        vm.prank(bob);
        ourToken.transferFrom(lisa, bob, 5 ether);

        // ourToken.transfer(lisa, bob, 5 ether); - if we do transfer, it will automatically set the _from to whoever is calling the function, so in this case it will set _from to bob, which is not what we want. We want to set _from to lisa, because bob is spending on behalf of lisa. So we need to use transferFrom instead of transfer to specify the _from address as lisa and the _to address as bob.

        assertEq(ourToken.balanceOf(bob), 5 ether);
        assertEq(ourToken.balanceOf(lisa), 95 ether);
    }

    // ─── Token metadata ───

    function testNameIsCorrect() public view {
        assertEq(ourToken.name(), "OurToken");
    }

    function testSymbolIsCorrect() public view {
        assertEq(ourToken.symbol(), "SONA");
    }

    function testDecimalsIs18() public view {
        assertEq(ourToken.decimals(), 18);
    }

    // ─── Supply ───

    function testInitialSupply() public view {
        assertEq(ourToken.totalSupply(), 1000 ether);
    }

    function testDeployerReceivesInitialSupply() public view {
        // msg.sender is the deployer inside setUp, they start with 1000 - 100 (transferred to lisa)
        assertEq(ourToken.balanceOf(msg.sender), 900 ether);
    }

    // ─── Transfers ───

    function testTransferTokens() public {
        vm.prank(lisa);
        ourToken.transfer(bob, 20 ether);

        assertEq(ourToken.balanceOf(bob), 20 ether);
        assertEq(ourToken.balanceOf(lisa), 80 ether);
    }

    function testTransferEmitsEvent() public {
        vm.prank(lisa);
        vm.expectEmit(true, true, false, true);
        emit Transfer(lisa, bob, 30 ether);
        ourToken.transfer(bob, 30 ether);
    }

    function testTransferFailsWhenInsufficientBalance() public {
        vm.prank(lisa);
        vm.expectRevert();
        ourToken.transfer(bob, 200 ether); // lisa only has 100
    }

    function testTransferToZeroAddressReverts() public {
        vm.prank(lisa);
        vm.expectRevert();
        ourToken.transfer(address(0), 10 ether);
    }

    function testTransferZeroAmount() public {
        vm.prank(lisa);
        ourToken.transfer(bob, 0);

        assertEq(ourToken.balanceOf(lisa), 100 ether);
        assertEq(ourToken.balanceOf(bob), 0);
    }

    // ─── Allowances & approve ───

    function testApproveSetAllowance() public {
        vm.prank(lisa);
        ourToken.approve(bob, 50 ether);

        assertEq(ourToken.allowance(lisa, bob), 50 ether);
    }

    function testApproveEmitsEvent() public {
        vm.prank(lisa);
        vm.expectEmit(true, true, false, true);
        emit Approval(lisa, bob, 50 ether);
        ourToken.approve(bob, 50 ether);
    }

    function testApproveOverwritesPreviousAllowance() public {
        vm.prank(lisa);
        ourToken.approve(bob, 50 ether);

        vm.prank(lisa);
        ourToken.approve(bob, 30 ether);

        assertEq(ourToken.allowance(lisa, bob), 30 ether);
    }

    // ─── transferFrom ───

    function testTransferFromDeductsAllowance() public {
        vm.prank(lisa);
        ourToken.approve(bob, 20 ether);

        vm.prank(bob);
        ourToken.transferFrom(lisa, bob, 10 ether);

        assertEq(ourToken.allowance(lisa, bob), 10 ether);
    }

    function testTransferFromFailsWithoutAllowance() public {
        vm.prank(bob);
        vm.expectRevert();
        ourToken.transferFrom(lisa, bob, 1 ether);
    }

    function testTransferFromFailsWhenExceedingAllowance() public {
        vm.prank(lisa);
        ourToken.approve(bob, 5 ether);

        vm.prank(bob);
        vm.expectRevert();
        ourToken.transferFrom(lisa, bob, 10 ether);
    }

    function testTransferFromToThirdParty() public {
        address charlie = makeAddr("charlie");

        vm.prank(lisa);
        ourToken.approve(bob, 40 ether);

        // bob sends lisa's tokens to charlie
        vm.prank(bob);
        ourToken.transferFrom(lisa, charlie, 25 ether);

        assertEq(ourToken.balanceOf(charlie), 25 ether);
        assertEq(ourToken.balanceOf(lisa), 75 ether);
        assertEq(ourToken.allowance(lisa, bob), 15 ether);
    }

    // ─── ERC20 events (declared so vm.expectEmit can reference them) ───

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}