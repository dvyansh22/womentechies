"""
Compile and deploy the Suraksha evidence contract to Polygon.
"""

from __future__ import annotations

import importlib.util
import json
import os
import sys
from pathlib import Path


BASE_DIR = Path(__file__).resolve().parent.parent
CONTRACTS_DIR = BASE_DIR / "contracts"
DEPLOYMENT_PATH = CONTRACTS_DIR / "deployment.json"
CONTRACT_FILE = CONTRACTS_DIR / "Suraksha.sol"
CONTRACT_NAME = "SurakshaEvidenceRegistry"
DEFAULT_SOLC_VERSION = "0.8.24"


def _ensure_project_runtime():
    required_modules = ("web3", "dotenv", "solcx")
    missing = [module for module in required_modules if importlib.util.find_spec(module) is None]
    if not missing:
        return

    venv_python = BASE_DIR / "venv310" / "Scripts" / "python.exe"
    current_python = Path(sys.executable).resolve()
    if venv_python.exists() and current_python != venv_python.resolve():
        os.execv(str(venv_python), [str(venv_python), str(Path(__file__).resolve()), *sys.argv[1:]])


_ensure_project_runtime()

from dotenv import load_dotenv
from eth_account import Account
from solcx import compile_standard, install_solc
from web3 import Web3
try:
    from web3.middleware import ExtraDataToPOAMiddleware
except ImportError:
    ExtraDataToPOAMiddleware = None
    from web3.middleware import geth_poa_middleware


def compile_contract(solc_version: str = DEFAULT_SOLC_VERSION) -> dict:
    install_solc(solc_version)

    source = CONTRACT_FILE.read_text(encoding="utf-8")
    compiled = compile_standard(
        {
            "language": "Solidity",
            "sources": {CONTRACT_FILE.name: {"content": source}},
            "settings": {
                "outputSelection": {
                    "*": {
                        "*": ["abi", "evm.bytecode.object"]
                    }
                }
            },
        },
        solc_version=solc_version,
    )

    contract_data = compiled["contracts"][CONTRACT_FILE.name][CONTRACT_NAME]
    return {
        "abi": contract_data["abi"],
        "bytecode": contract_data["evm"]["bytecode"]["object"],
        "solc_version": solc_version,
    }


def deploy_contract(provider_url: str, private_key: str, chain_id: int, writer_address: str | None = None):
    web3 = Web3(Web3.HTTPProvider(provider_url))
    if ExtraDataToPOAMiddleware is not None:
        web3.middleware_onion.inject(ExtraDataToPOAMiddleware, layer=0)
    else:
        web3.middleware_onion.inject(geth_poa_middleware, layer=0)
    if not web3.is_connected():
        raise RuntimeError("Failed to connect to Polygon RPC.")

    compiled = compile_contract()
    account = Account.from_key(private_key)
    deployer_address = Web3.to_checksum_address(account.address)
    writer_address = Web3.to_checksum_address(writer_address or deployer_address)

    contract_factory = web3.eth.contract(
        abi=compiled["abi"],
        bytecode=compiled["bytecode"],
    )

    nonce = web3.eth.get_transaction_count(deployer_address)
    tx_params = {
        "from": deployer_address,
        "nonce": nonce,
        "chainId": chain_id,
    }
    tx_params.update(_build_fee_params(web3))

    constructor_call = contract_factory.constructor(writer_address)
    estimated_gas = constructor_call.estimate_gas({"from": deployer_address})
    tx_params["gas"] = int(estimated_gas * 1.2)

    transaction = constructor_call.build_transaction(tx_params)
    signed_txn = web3.eth.account.sign_transaction(transaction, private_key)
    raw_txn = getattr(signed_txn, "rawTransaction", None) or getattr(signed_txn, "raw_transaction")
    tx_hash = web3.eth.send_raw_transaction(raw_txn)
    receipt = web3.eth.wait_for_transaction_receipt(tx_hash)

    deployment = {
        "network": "polygon-amoy" if chain_id == 80002 else "polygon",
        "chain_id": chain_id,
        "contract_name": CONTRACT_NAME,
        "contract_address": receipt.contractAddress,
        "deployment_tx": tx_hash.hex(),
        "block_number": receipt.blockNumber,
        "deployer": deployer_address,
        "writer_address": writer_address,
        "rpc_url": provider_url,
        "solc_version": compiled["solc_version"],
        "abi": compiled["abi"],
    }

    DEPLOYMENT_PATH.write_text(json.dumps(deployment, indent=2), encoding="utf-8")
    return deployment


def _build_fee_params(web3: Web3) -> dict:
    latest_block = web3.eth.get_block("latest")
    base_fee = latest_block.get("baseFeePerGas")
    if base_fee is not None:
        try:
            priority_fee = web3.eth.max_priority_fee
        except Exception:
            priority_fee = web3.to_wei(30, "gwei")
        return {
            "maxPriorityFeePerGas": int(priority_fee),
            "maxFeePerGas": int(base_fee * 2 + priority_fee),
        }

    return {"gasPrice": web3.eth.gas_price}


def main():
    load_dotenv(BASE_DIR / ".env")

    provider_url = os.getenv("BLOCKCHAIN_PROVIDER", "https://rpc-amoy.polygon.technology/")
    private_key = os.getenv("ETHEREUM_PRIVATE_KEY", "")
    chain_id = int(os.getenv("POLYGON_CHAIN_ID", "80002"))
    writer_address = os.getenv("ETHEREUM_ACCOUNT", "")

    if not private_key:
        raise RuntimeError("ETHEREUM_PRIVATE_KEY is required to deploy the contract.")

    deployment = deploy_contract(provider_url, private_key, chain_id, writer_address)
    print("Contract deployed successfully.")
    print(json.dumps(deployment, indent=2))


if __name__ == "__main__":
    main()
