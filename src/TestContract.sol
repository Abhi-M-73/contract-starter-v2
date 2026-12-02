// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract TestContract {
    uint256 public value;

    error CannotDecrementBelowZero();

    event ValueUpdated(uint256 newValue);

    function setValue(uint256 newValue) external {
        value = newValue;
        emit ValueUpdated(newValue);
    }

    function increment() external {
        value += 1;
        emit ValueUpdated(value);
    }

    function decrement() external {
        if (value == 0) revert CannotDecrementBelowZero();
        value -= 1;
        emit ValueUpdated(value);
    }

    function reset() external {
        value = 0;
        emit ValueUpdated(value);
    }
}
