// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

// We dont need to create a helper config here, because our token should work the same regardless of chain.

import {Script} from "forge-std/Script.sol";
import {OurToken} from "../src/OurToken.sol";

contract DeployOurToken is Script{
    uint256 public constant INITIAL_SUPPLY = 1000 ether;
    function run() external returns (OurToken){
        vm.startBroadcast();
        OurToken sona = new OurToken(INITIAL_SUPPLY);
        vm.stopBroadcast();
        return sona;
    }
}
