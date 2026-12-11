// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Script, console2} from "forge-std/Script.sol";
import {Counter} from "../src/Counter.sol";

/// @notice Deploys Counter. Works against local EVM (no broadcast) or a running Anvil (with --broadcast).
///
/// Key handling: this script NEVER contains a private key. Signing comes from CLI flags:
///   --private-key $PRIVATE_KEY   (value read from your environment / .env)
///   --account <name>             (encrypted keystore created with `cast wallet import`) — safest
///
/// Environment variables:
///   INITIAL_NUMBER  optional starting value (defaults to 0)
contract DeployCounter is Script {
    function run() external returns (Counter counter) {
        uint256 initialNumber = vm.envOr("INITIAL_NUMBER", uint256(0));

        // Without arguments, startBroadcast uses the signer supplied on the command line.
        vm.startBroadcast();
        counter = new Counter(initialNumber);
        vm.stopBroadcast();

        console2.log("Counter deployed at:", address(counter));
        console2.log("Initial number:", counter.number());
    }
}
