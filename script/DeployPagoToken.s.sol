// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {PagoToken} from "../src/PagoToken.sol";

contract DeployPagoToken is Script {
    // Suministro inicial: 1.000.000 ECOBI (6 decimales) para el operador
    uint256 constant SUMINISTRO_INICIAL = 1_000_000e6;

    function run() external returns (PagoToken token) {
        vm.startBroadcast();
        // Quien firma el deploy (tu wallet curso-dapps) queda como dueño
        (, address deployer,) = vm.readCallers();
        token = new PagoToken(deployer, SUMINISTRO_INICIAL);
        vm.stopBroadcast();

        console.log("PagoToken (ECOBI) desplegado en:", address(token));
        console.log("Owner:", token.owner());
    }
}
