// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Permit} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title EcoBici Saldo (ECOBI)
/// @notice Token de saldo prepago de la pasarela EcoBici Smart.
///         1 ECOBI = 1 peso argentino de saldo (viaje = 2.100 ECOBI; pase mensual = 21.000 ECOBI).
contract PagoToken is ERC20, ERC20Permit, Ownable {
    constructor(address initialOwner, uint256 initialSupply)
        ERC20("EcoBici Saldo", "ECOBI")
        ERC20Permit("EcoBici Saldo")
        Ownable(initialOwner)
    {
        // Stock inicial para el operador (en el deploy: 1.000.000 ECOBI)
        _mint(initialOwner, initialSupply);
    }

    /// @notice 6 decimales, como los tokens de pago (USDC). 1 ECOBI = 1.000.000 unidades mínimas.
    function decimals() public pure override returns (uint8) {
        return 6;
    }

    /// @notice Emite saldo nuevo cuando un usuario carga pesos. Solo el operador (dueño).
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }
}
