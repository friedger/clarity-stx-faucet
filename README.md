# STX Faucet

A Clarity smart contract that allows users to exchange sBTC for STX at a configurable ratio.

## Overview

This faucet contract enables users to receive 1 STX in exchange for sBTC. The exchange ratio between sBTC and STX is managed by the faucet provider and can be updated hourly.

## Public Functions

### `request-one-stx`

Request 1 STX from the faucet by sending sBTC.

**Parameters:** None

**Returns:** `(response bool uint)`

**Behavior:**
- Requires a transaction sponsor (the faucet provider)
- Transfers sBTC from the caller to the sponsor based on the current ratio
- Transfers 1 STX from the contract to the caller

**Errors:**
- `u401` - Unauthorized
- `u500` - Not a sponsored transaction

---

### `admin-update-sbtc-to-stx-ratio`

Update the sBTC to STX exchange ratio. Only callable by the faucet provider.

**Parameters:**
- `new-ratio` (uint): The new sBTC amount required per 1 STX

**Returns:** `(response uint uint)`

**Behavior:**
- Sets a new ratio that takes effect after 1 hour
- Prints the new ratio and the time it will take effect

**Errors:**
- `u401` - Caller is not the faucet provider

---

### `admin-sweep-faucet`

Withdraw all STX from the faucet contract. Only callable by the faucet provider.

**Parameters:** None

**Returns:** `(response bool uint)`

**Behavior:**
- Transfers the entire STX balance of the contract to the faucet provider

**Errors:**
- `u401` - Caller is not the faucet provider

## Constants

- `faucet-provider`: The deployer of the contract (admin)
- `one-stx`: 1,000,000 microSTX (1 STX)
- `one-hour`: 3,600 seconds

## License

See LICENSE file for details.
