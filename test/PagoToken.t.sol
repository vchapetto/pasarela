// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IERC20Errors} from "@openzeppelin/contracts/interfaces/draft-IERC6093.sol";
import {PagoToken} from "../src/PagoToken.sol";

contract PagoTokenTest is Test {
    PagoToken token;
    address owner = makeAddr("owner");
    address alice = makeAddr("alice");

    uint256 constant SUMINISTRO = 1_000_000e6; // 1.000.000 ECOBI
    uint256 constant VIAJE = 2_100e6;          // 1 viaje = 2.100 ECOBI
    uint256 constant PASE_MENSUAL = 21_000e6;  // 1 pase = 21.000 ECOBI

    function setUp() public {
        token = new PagoToken(owner, SUMINISTRO);
    }

    // ---------- Tests de la consigna (ajustados a ECOBI) ----------

    function test_NombreYSimbolo() public view {
        assertEq(token.name(), "EcoBici Saldo");
        assertEq(token.symbol(), "ECOBI");
    }

    function test_InitialSupplyGoesToOwner() public view {
        assertEq(token.balanceOf(owner), SUMINISTRO);
        assertEq(token.totalSupply(), SUMINISTRO);
        assertEq(token.decimals(), 6);
    }

    function test_ApproveAndTransferFrom() public {
        vm.prank(owner);
        token.approve(alice, 50e6);

        vm.prank(alice);
        token.transferFrom(owner, alice, 30e6);

        assertEq(token.allowance(owner, alice), 20e6);
        assertEq(token.balanceOf(alice), 30e6);
    }

    function test_MintRevertsIfNotOwner() public {
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, alice));
        token.mint(alice, 1);
    }

    function test_MintPorElDueno() public {
        // Recarga: Alice paga un pase mensual en pesos y el operador le emite el saldo
        vm.prank(owner);
        token.mint(alice, PASE_MENSUAL);

        assertEq(token.balanceOf(alice), PASE_MENSUAL);
        assertEq(token.totalSupply(), SUMINISTRO + PASE_MENSUAL);
    }

    function testFuzz_Transfer(uint256 amount) public {
        amount = bound(amount, 0, token.balanceOf(owner));
        vm.prank(owner);
        token.transfer(alice, amount);
        assertEq(token.balanceOf(alice), amount);
    }

    // ---------- Tests nuevos pedidos por la consigna ----------

    // 1) Evento Transfer con vm.expectEmit
    function test_TransferEmiteEvento() public {
        vm.expectEmit(true, true, false, true, address(token));
        emit IERC20.Transfer(owner, alice, VIAJE);

        vm.prank(owner);
        token.transfer(alice, VIAJE);
    }

    // 2) Transferir más que el saldo revierte con ERC20InsufficientBalance
    function test_TransferRevierteSinSaldo() public {
        // Alice tiene 0 ECOBI e intenta pagar un viaje
        vm.prank(alice);
        vm.expectRevert(
            abi.encodeWithSelector(IERC20Errors.ERC20InsufficientBalance.selector, alice, 0, VIAJE)
        );
        token.transfer(owner, VIAJE);
    }

    // 3) Permit (EIP-2612): una firma fuera de la cadena reemplaza al approve
    function test_Permit() public {
        (address signer, uint256 signerKey) = makeAddrAndKey("signer");
        address spender = alice;
        uint256 value = PASE_MENSUAL;
        uint256 deadline = block.timestamp + 1 hours;

        bytes32 permitTypehash = keccak256(
            "Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)"
        );
        bytes32 structHash = keccak256(
            abi.encode(permitTypehash, signer, spender, value, token.nonces(signer), deadline)
        );
        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", token.DOMAIN_SEPARATOR(), structHash));

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, digest);

        // Cualquiera puede enviar la firma (el firmante no paga gas)
        token.permit(signer, spender, value, deadline, v, r, s);

        assertEq(token.allowance(signer, spender), value);
        assertEq(token.nonces(signer), 1); // el nonce sube: la misma firma no se puede reusar
    }
}
