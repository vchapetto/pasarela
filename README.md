## Foundry

**Foundry is a blazing fast, portable and modular toolkit for Ethereum application development written in Rust.**

Foundry consists of:

- **Forge**: Ethereum testing framework (like Truffle, Hardhat and DappTools).
- **Cast**: Swiss army knife for interacting with EVM smart contracts, sending transactions and getting chain data.
- **Anvil**: Local Ethereum node, akin to Ganache, Hardhat Network.
- **Chisel**: Fast, utilitarian, and verbose solidity REPL.

## Documentation

https://book.getfoundry.sh/

## Usage

### Build

```shell
$ forge build
```

### Test

```shell
$ forge test
```

### Format

```shell
$ forge fmt
```

### Gas Snapshots

```shell
$ forge snapshot
```

### Anvil

```shell
$ anvil
```

### Deploy

```shell
$ forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>
```

### Cast

```shell
$ cast <subcommand>
```

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```

---

## Lab Clase 2 — Token ECOBI (EcoBici Saldo)

Token ERC-20 de saldo prepago de la pasarela EcoBici Smart, desplegado en Base Sepolia (chain id 84532).

### Cambio respecto del Curso 2
En el TP del Curso 2 el modelo de EcoBici Smart no definía un token: el contrato usaba un depósito de
garantía en ETH (0,01 ETH por viaje). Para la pasarela del trabajo final se reemplaza ese esquema por
un token propio de saldo prepago (ECOBI) y se elimina el depósito. La tokenomics se diseñó en este lab
a partir de las tarifas del modelo financiero del Curso 2.

### Decisiones de diseño
- **Nombre y símbolo:** EcoBici Saldo / ECOBI.
- **Unidad:** 1 ECOBI = 1 peso argentino de saldo. Así las tarifas del modelo se leen directo:
  un viaje ocasional = 2.100 ECOBI y un pase mensual = 21.000 ECOBI.
- **Decimales: 6.** Es el estándar de los tokens de pago (por ejemplo, USDC). Para montos en pesos
  no hacen falta 18 decimales; con 6 alcanza para fracciones de centavo y los montos en unidades
  mínimas son más cortos y legibles (1 ECOBI = 1.000.000 unidades mínimas).
- **Suministro inicial:** 1.000.000 ECOBI, asignados al operador (dueño del contrato) como stock
  inicial para recargas y pruebas.
- **Emisión (`mint`):** se mantiene, solo para el dueño (`onlyOwner`). En un sistema de saldo prepago,
  cada vez que un usuario carga pesos hay que emitir el saldo equivalente; sin `mint` el sistema se
  quedaría sin saldo para vender.
- **Riesgo de `mint`:** el operador podría emitir tokens sin el respaldo en pesos correspondiente,
  lo que afectaría a quien recibe ECOBI como medio de pago. Mejoras posibles para el trabajo final:
  un tope máximo de emisión, publicar el respaldo, o exigir la firma del municipio para emitir
  (multisig).
