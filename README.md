# Decentralized Renewable Energy Settlement Grid

## Overview

This project implements a decentralized settlement layer for local renewable energy communities. Participants with rooftop solar or small wind assets can trade surplus power peer-to-peer, while the system keeps transparent records of meter data, trades, tariffs, and net settlements.

A neighborhood of 500 households with rooftop solar can use this system to trade in near real time and settle payments at the end of each day, reducing overhead and improving price transparency.

## Architecture

The Clarinet workspace is organized as:

- `Clarinet.toml` – Clarinet project configuration
- `contracts/` – Clarity smart contracts
- `settings/` – network configurations
- `tests/` – test scaffolding
- `package.json`, `tsconfig.json` – tooling for tests/scripts

The system is conceptually split into four contracts (each self-contained, no traits or cross-contract calls):

- `meter-data-anchor`
- `p2p-energy-market`
- `settlement-engine`
- `tariff-and-regulation-registry`

## Contracts

### `meter-data-anchor`

Anchors signed smart-meter readings on-chain. Each reading associates a household address with a time window and the amount of energy produced or consumed in kWh.

### `p2p-energy-market`

Implements the core peer-to-peer market: participants post buy and sell orders for specific time windows and quantities. A simple matching mechanism determines trades and clearing prices for local time slots.

### `settlement-engine`

Computes net positions for each participant over a settlement period (e.g. hourly or daily), then triggers tokenized payments or credits (off-chain in this simplified model) while applying grid fees and basic taxes.

### `tariff-and-regulation-registry`

Stores tariff structures, grid fees, and regulatory caps or limits (for example, maximum export per household per hour). Other systems can read this data to ensure trades comply with local rules.

## Branching strategy

- `main`: Clarinet initialization files, configuration, and this README.
- `development`: All contract implementations and ongoing work.

## Development notes

- Contracts are written in Clarity (`.clar`) and validated with `clarinet check`.
- No traits or cross-contract calls are used.
- Read-only functions will be used by off-chain components to compute bills, visualize trades, and audit settlements.

## Getting started

From the project root:

1. Install dependencies (if needed):
   - `npm install`
2. Run checks:
   - `clarinet check`
3. Run tests (once implemented):
   - `npm test`

