// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {TestContract} from "../src/TestContract.sol";

contract TestContractTest is Test {
    TestContract public target;

    function setUp() public {
        target = new TestContract();
    }

    function testSetValue() public {
        target.setValue(42);
        assertEq(target.value(), 42);
    }

    function testIncrementAndDecrement() public {
        target.setValue(10);
        target.increment();
        assertEq(target.value(), 11);

        target.decrement();
        assertEq(target.value(), 10);
    }

    function testRevertWhenDecrementBelowZero() public {
        vm.expectRevert(TestContract.CannotDecrementBelowZero.selector);
        target.decrement();
    }

    function testFuzzSetValue(uint256 randomValue) public {
        target.setValue(randomValue);
        assertEq(target.value(), randomValue);
    }
}
