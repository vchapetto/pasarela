// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// SOLO PARA PRACTICA: version parchada (CEI + ReentrancyGuard). No desplegar.
contract VulnerableVault is ReentrancyGuard {
    mapping(address => uint256) public balances;

    function deposit() external payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw() external nonReentrant {
        // Checks
        uint256 amount = balances[msg.sender];
        require(amount > 0, "nothing to withdraw");
        // Effects: el saldo se pone en 0 ANTES de mandar el ETH
        balances[msg.sender] = 0;
        // Interactions: la llamada externa va al final
        (bool ok,) = msg.sender.call{value: amount}("");
        require(ok, "transfer failed");
    }
}