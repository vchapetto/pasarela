// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract Counter {
    // Custom errors: reemplazan a los textos de require
    error NotOwner(address caller);
    error MaxReached(uint256 current);

    // Evento que se emite cada vez que cambia number
    event NumberSet(address indexed by, uint256 oldValue, uint256 newValue);

    uint256 public constant MAX = 100; // el límite, fijo en el código
    address public immutable owner; // se fija una sola vez, al desplegar
    uint256 public number;

    constructor() {
        owner = msg.sender;
    }

    function setNumber(uint256 newNumber) public {
        if (msg.sender != owner) revert NotOwner(msg.sender);
        uint256 oldValue = number;
        number = newNumber;
        emit NumberSet(msg.sender, oldValue, newNumber);
    }

    function increment() public {
        uint256 current = number; // lee storage una sola vez
        if (current >= MAX) revert MaxReached(current);
        uint256 newValue = current + 1;
        number = newValue;
        emit NumberSet(msg.sender, current, newValue);
    }
}
