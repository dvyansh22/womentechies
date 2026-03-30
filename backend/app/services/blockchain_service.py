"""
Blockchain adapter with safe mock fallback.
"""

from __future__ import annotations

import hashlib
import logging
from typing import Any


logger = logging.getLogger(__name__)


class BlockchainService:
    def __init__(self, config):
        self.network = _cfg(config, "BLOCKCHAIN_NETWORK", "polygon-amoy")
        self.provider_url = _cfg(config, "BLOCKCHAIN_PROVIDER", "")
        self.contract_address = _cfg(config, "CONTRACT_ADDRESS", "")
        self.contract_abi = _cfg(config, "CONTRACT_ABI", [])
        self.chain_id = int(_cfg(config, "POLYGON_CHAIN_ID", 80002))
        self.account = _cfg(config, "ETHEREUM_ACCOUNT", "")
        self.private_key = _cfg(config, "ETHEREUM_PRIVATE_KEY", "")
        self.mock_mode = True
        self.web3 = None
        self.contract = None
        self._mock_storage = {}

        if self.provider_url and self.contract_address and self.contract_abi and self.private_key:
            try:
                from eth_account import Account
                from web3 import Web3
                from web3.middleware import geth_poa_middleware

                self.web3 = Web3(Web3.HTTPProvider(self.provider_url))
                self.web3.middleware_onion.inject(geth_poa_middleware, layer=0)
                if self.web3.is_connected():
                    derived_address = Account.from_key(self.private_key).address
                    self.account = Web3.to_checksum_address(self.account or derived_address)
                    self.contract = self.web3.eth.contract(
                        address=Web3.to_checksum_address(self.contract_address),
                        abi=self.contract_abi,
                    )
                    self.mock_mode = False
            except Exception as exc:
                logger.warning("Blockchain unavailable, using mock mode: %s", exc)

    def store_evidence(self, complaint_id: int | str, evidence_hash: str) -> dict:
        if self.mock_mode:
            complaint_key = int(complaint_id)
            normalized_hash = _normalize_hash(evidence_hash)
            tx_hash = "0x" + hashlib.sha256(
                f"{complaint_key}:{normalized_hash}".encode("utf-8")
            ).hexdigest()
            self._mock_storage[complaint_key] = normalized_hash
            return {"success": True, "tx_hash": tx_hash, "mock": True}

        try:
            complaint_key = int(complaint_id)
            evidence_key = _hash_to_bytes32(self.web3, evidence_hash)
            function_call = self.contract.functions.storeEvidence(complaint_key, evidence_key)
            txn_params = {
                "from": self.account,
                "nonce": self.web3.eth.get_transaction_count(self.account),
                "chainId": self.chain_id,
            }
            txn_params.update(_build_fee_params(self.web3))
            txn_params["gas"] = int(function_call.estimate_gas({"from": self.account}) * 1.2)

            txn = function_call.build_transaction(
                {
                    **txn_params,
                }
            )
            signed_txn = self.web3.eth.account.sign_transaction(txn, self.private_key)
            raw_txn = getattr(signed_txn, "rawTransaction", None) or getattr(signed_txn, "raw_transaction")
            tx_hash = self.web3.eth.send_raw_transaction(raw_txn)
            receipt = self.web3.eth.wait_for_transaction_receipt(tx_hash)
            return {
                "success": True,
                "tx_hash": tx_hash.hex(),
                "mock": False,
                "block_number": receipt.blockNumber,
                "contract_address": self.contract_address,
                "network": self.network,
            }
        except Exception as exc:
            logger.exception("Blockchain store failed, falling back to mock hash")
            complaint_key = int(complaint_id)
            normalized_hash = _normalize_hash(evidence_hash)
            tx_hash = "0x" + hashlib.sha256(
                f"fallback:{complaint_key}:{normalized_hash}".encode("utf-8")
            ).hexdigest()
            self._mock_storage[complaint_key] = normalized_hash
            return {"success": True, "tx_hash": tx_hash, "mock": True, "warning": str(exc)}

    def get_evidence(self, complaint_id: int | str) -> dict:
        complaint_key = int(complaint_id)
        if self.mock_mode:
            return {
                "success": True,
                "complaint_id": complaint_key,
                "hash": self._mock_storage.get(complaint_key),
                "timestamp": None,
                "exists": complaint_key in self._mock_storage,
                "mock": True,
            }

        try:
            evidence_hash, timestamp, exists = self.contract.functions.getEvidence(complaint_key).call()
            return {
                "success": True,
                "complaint_id": complaint_key,
                "hash": _bytes32_to_hex(evidence_hash),
                "timestamp": int(timestamp) if exists else None,
                "exists": bool(exists),
                "mock": False,
            }
        except Exception as exc:
            logger.exception("Blockchain read failed")
            return {"success": False, "error": str(exc)}

    def verify_evidence(self, complaint_id: int | str, evidence_hash: str) -> bool:
        result = self.get_evidence(complaint_id)
        if not result.get("success") or not result.get("exists"):
            return False
        return result.get("hash") == _normalize_hash(evidence_hash)


def _hash_to_bytes32(web3, value: str):
    normalized = _normalize_hash(value)
    return web3.to_bytes(hexstr=f"0x{normalized}")


def _bytes32_to_hex(value: Any) -> str:
    if hasattr(value, "hex"):
        hex_value = value.hex()
    else:
        hex_value = bytes(value).hex()
    return hex_value[2:] if hex_value.startswith("0x") else hex_value


def _normalize_hash(value: str) -> str:
    normalized = str(value).lower().strip()
    if normalized.startswith("0x"):
        normalized = normalized[2:]
    if len(normalized) != 64:
        raise ValueError("Evidence hash must be a 32-byte SHA-256 hex string.")
    return normalized


def _build_fee_params(web3) -> dict:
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


def _cfg(config, key: str, default=None):
    if hasattr(config, key):
        return getattr(config, key)
    return config.get(key, default)
