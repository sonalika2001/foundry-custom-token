// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract OurToken is ERC20 {
    constructor(uint256 initialSupply) ERC20("OurToken","SONA"){
        // The ERC20 contract from OpenZeppelin has a built-in _mint function that allows us to create new tokens and assign them to an address. In this case, we are minting the initial supply of tokens to the address that deploys the contract (msg.sender).
        _mint(msg.sender, initialSupply);
    }
}