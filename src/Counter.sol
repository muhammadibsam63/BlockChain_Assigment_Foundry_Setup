// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title Counter
/// @notice A tiny beginner-friendly contract that stores a single number.
/// @dev Used to learn Foundry: build, test, deploy, and interact with it.
contract Counter {
    /// @notice The current stored value. Public, so Solidity generates a `number()` getter.
    uint256 public number;

    /// @notice Emitted when the number is set directly with `setNumber`.
    event NumberSet(address indexed by, uint256 oldValue, uint256 newValue);

    /// @notice Emitted when `increment` succeeds.
    event Incremented(address indexed by, uint256 newValue);

    /// @notice Emitted when `decrement` succeeds.
    event Decremented(address indexed by, uint256 newValue);

    /// @notice Reverts when `setNumber` is called with the value already stored.
    error ValueUnchanged(uint256 value);

    /// @notice Reverts when `decrement` is called while the number is zero.
    error CounterUnderflow();

    /// @notice Reverts when `increment` is called while the number is at its maximum.
    error CounterOverflow();

    /// @param initialNumber The starting value stored in the contract.
    constructor(uint256 initialNumber) {
        number = initialNumber;
    }

    /// @notice Sets the stored number to `newNumber`.
    /// @param newNumber The new value to store.
    function setNumber(uint256 newNumber) external {
        if (newNumber == number) revert ValueUnchanged(newNumber);
        emit NumberSet(msg.sender, number, newNumber);
        number = newNumber;
    }

    /// @notice Adds 1 to the stored number.
    function increment() external {
        if (number == type(uint256).max) revert CounterOverflow();
        number++;
        emit Incremented(msg.sender, number);
    }

    /// @notice Subtracts 1 from the stored number.
    function decrement() external {
        if (number == 0) revert CounterUnderflow();
        number--;
        emit Decremented(msg.sender, number);
    }
}
