// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test} from "forge-std/Test.sol";
import {Counter} from "../src/Counter.sol";

contract CounterTest is Test {
    Counter internal counter;

    // Re-declared so vm.expectEmit can match them.
    event NumberSet(address indexed by, uint256 oldValue, uint256 newValue);
    event Incremented(address indexed by, uint256 newValue);
    event Decremented(address indexed by, uint256 newValue);

    function setUp() public {
        counter = new Counter(0);
    }

    // ---------- Initial state ----------

    function test_InitialStateIsZero() public view {
        assertEq(counter.number(), 0);
    }

    function test_ConstructorSetsInitialNumber() public {
        Counter c = new Counter(42);
        assertEq(c.number(), 42);
    }

    // ---------- setNumber ----------

    function test_SetNumber() public {
        counter.setNumber(5);
        assertEq(counter.number(), 5);
    }

    function test_SetNumberRevertsWhenUnchanged() public {
        vm.expectRevert(abi.encodeWithSelector(Counter.ValueUnchanged.selector, 0));
        counter.setNumber(0);
    }

    // ---------- increment ----------

    function test_Increment() public {
        counter.increment();
        assertEq(counter.number(), 1);
    }

    function test_IncrementRevertsAtMax() public {
        Counter maxCounter = new Counter(type(uint256).max);
        vm.expectRevert(Counter.CounterOverflow.selector);
        maxCounter.increment();
    }

    // ---------- decrement ----------

    function test_Decrement() public {
        counter.setNumber(10);
        counter.decrement();
        assertEq(counter.number(), 9);
    }

    function test_DecrementRevertsAtZero() public {
        vm.expectRevert(Counter.CounterUnderflow.selector);
        counter.decrement();
    }

    // ---------- Events ----------

    function test_EmitsNumberSet() public {
        vm.expectEmit(true, false, false, true);
        emit NumberSet(address(this), 0, 7);
        counter.setNumber(7);
    }

    function test_EmitsIncremented() public {
        vm.expectEmit(true, false, false, true);
        emit Incremented(address(this), 1);
        counter.increment();
    }

    function test_EmitsDecremented() public {
        counter.setNumber(1);
        vm.expectEmit(true, false, false, true);
        emit Decremented(address(this), 0);
        counter.decrement();
    }

    // ---------- Boundaries & fuzzing ----------

    function test_BoundaryAtMaxUint256() public {
        counter.setNumber(type(uint256).max - 1);
        counter.increment();
        assertEq(counter.number(), type(uint256).max);
    }

    function testFuzz_SetNumber(uint256 x) public {
        vm.assume(x != 0); // 0 is the initial value and would revert
        counter.setNumber(x);
        assertEq(counter.number(), x);
    }

    function testFuzz_IncrementThenDecrementRestores(uint256 start) public {
        vm.assume(start != type(uint256).max);
        Counter c = new Counter(start);
        c.increment();
        c.decrement();
        assertEq(c.number(), start);
    }
}
