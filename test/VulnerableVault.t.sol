// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {VulnerableVault} from "../src/VulnerableVault.sol";

/// Contrato atacante: deposita poco y retira una y otra vez antes de que el vault ponga su saldo en 0.
contract Attacker {
    VulnerableVault public vault;

    constructor(VulnerableVault _vault) {
        vault = _vault;
    }

    function attack() external payable {
        vault.deposit{value: msg.value}();
        vault.withdraw();
    }

    // Se ejecuta cada vez que el vault le manda ETH: vuelve a entrar a withdraw()
    receive() external payable {
        if (address(vault).balance >= 1 ether) {
            vault.withdraw();
        }
    }
}

contract VulnerableVaultTest is Test {
    VulnerableVault vault;
    Attacker attacker;
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        vault = new VulnerableVault();
        attacker = new Attacker(vault);

        // Dos usuarios honestos depositan 5 ETH cada uno
        vm.deal(alice, 5 ether);
        vm.prank(alice);
        vault.deposit{value: 5 ether}();

        vm.deal(bob, 5 ether);
        vm.prank(bob);
        vault.deposit{value: 5 ether}();
    }

    function test_ReentrancyAttackFailsAfterPatch() public {
        // Con CEI + nonReentrant, el reingreso revierte y todo el ataque se cancela
        vm.expectRevert(bytes("transfer failed"));
        attacker.attack{value: 1 ether}();

        // Los fondos de Alice y Bob siguen en el vault
        assertEq(address(vault).balance, 10 ether);
        assertEq(vault.balances(alice), 5 ether);
        assertEq(vault.balances(bob), 5 ether);
    }

    function test_HonestUserCanWithdraw() public {
        // Un usuario comun puede seguir retirando lo suyo
        vm.prank(alice);
        vault.withdraw();
        assertEq(alice.balance, 5 ether);
        assertEq(vault.balances(alice), 0);
    }
}