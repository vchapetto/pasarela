// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {IERC721Errors} from "@openzeppelin/contracts/interfaces/draft-IERC6093.sol";
import {PaymentReceipt} from "../src/PaymentReceipt.sol";

contract PaymentReceiptTest is Test {
    PaymentReceipt receipt;
    address owner = makeAddr("owner");
    address alice = makeAddr("alice");
    string constant URI = "ipfs://bafyExampleCid/receipt-0.json";

    function setUp() public {
        receipt = new PaymentReceipt(owner);
    }

    // ---------- Tests base de la consigna ----------

    function test_OwnerMintsReceipt() public {
        vm.prank(owner);
        uint256 id = receipt.mintReceipt(alice, URI);
        assertEq(id, 0);
        assertEq(receipt.ownerOf(0), alice);
        assertEq(receipt.tokenURI(0), URI);
    }

    function test_RevertWhen_NonOwnerMints() public {
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, alice));
        vm.prank(alice);
        receipt.mintReceipt(alice, URI);
    }

    function testFuzz_IdsAreSequential(uint8 n) public {
        vm.startPrank(owner);
        for (uint256 i = 0; i < n; i++) {
            assertEq(receipt.mintReceipt(alice, URI), i);
        }
        vm.stopPrank();
        assertEq(receipt.balanceOf(alice), n);
    }

    // ---------- Tests propios ----------

    // 1. Al mintear se emite ReceiptIssued con id, destinatario y URI correctos
    function test_EmitsReceiptIssued() public {
        vm.expectEmit(address(receipt));
        emit PaymentReceipt.ReceiptIssued(0, alice, URI);
        vm.prank(owner);
        receipt.mintReceipt(alice, URI);
    }

    // 2. Consultar el dueño de un recibo que no existe revierte
    function test_RevertWhen_OwnerOfNonexistentToken() public {
        vm.expectRevert(abi.encodeWithSelector(IERC721Errors.ERC721NonexistentToken.selector, 99));
        receipt.ownerOf(99);
    }

    // 3. _safeMint rechaza un contrato que no implementa onERC721Received
    //    (este contrato de test no lo implementa)
    function test_RevertWhen_MintToNonReceiverContract() public {
        vm.expectRevert(abi.encodeWithSelector(IERC721Errors.ERC721InvalidReceiver.selector, address(this)));
        vm.prank(owner);
        receipt.mintReceipt(address(this), URI);
    }
}
