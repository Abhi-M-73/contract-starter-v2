// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {TestContract} from "../src/TestContract.sol";

/**
 * @title Deploy
 * @notice Foundry deployment script for TestContract.
 *         Run on local Anvil: forge script script/Deploy.s.sol:Deploy --rpc-url http://127.0.0.1:8545 --broadcast
 */
contract Deploy is Script {
    function run() external returns (TestContract deployed) {
        vm.startBroadcast();
        deployed = new TestContract();
        vm.stopBroadcast();

        console.log("TestContract deployed to:", address(deployed));
    }
}
