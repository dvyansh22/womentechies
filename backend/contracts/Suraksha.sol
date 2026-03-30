// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title SurakshaEvidenceRegistry
 * @notice Stores only evidence hashes and timestamps for incident reports.
 * @dev Deploy on Polygon Amoy for testing, then Polygon PoS mainnet for production.
 */
contract SurakshaEvidenceRegistry {
    struct EvidenceRecord {
        bytes32 evidenceHash;
        uint256 timestamp;
        bool exists;
    }

    address public owner;
    mapping(address => bool) public authorizedWriters;
    mapping(uint256 => EvidenceRecord) private evidenceRecords;

    event EvidenceStored(
        uint256 indexed complaintId,
        bytes32 indexed evidenceHash,
        uint256 timestamp
    );
    event WriterAuthorized(address indexed writer);
    event WriterRevoked(address indexed writer);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    modifier onlyOwner() {
        require(msg.sender == owner, "Suraksha: caller is not the owner");
        _;
    }

    modifier onlyWriter() {
        require(authorizedWriters[msg.sender], "Suraksha: caller is not an authorized writer");
        _;
    }

    constructor(address initialWriter) {
        owner = msg.sender;
        authorizedWriters[msg.sender] = true;
        emit WriterAuthorized(msg.sender);

        if (initialWriter != address(0) && initialWriter != msg.sender) {
            authorizedWriters[initialWriter] = true;
            emit WriterAuthorized(initialWriter);
        }
    }

    function authorizeWriter(address writer) external onlyOwner {
        require(writer != address(0), "Suraksha: invalid writer");
        authorizedWriters[writer] = true;
        emit WriterAuthorized(writer);
    }

    function revokeWriter(address writer) external onlyOwner {
        require(writer != address(0), "Suraksha: invalid writer");
        authorizedWriters[writer] = false;
        emit WriterRevoked(writer);
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "Suraksha: invalid owner");
        address previousOwner = owner;
        owner = newOwner;
        authorizedWriters[newOwner] = true;
        emit OwnershipTransferred(previousOwner, newOwner);
    }

    function storeEvidence(uint256 complaintId, bytes32 evidenceHash) external onlyWriter {
        require(complaintId > 0, "Suraksha: invalid complaint id");
        require(evidenceHash != bytes32(0), "Suraksha: invalid evidence hash");
        require(!evidenceRecords[complaintId].exists, "Suraksha: evidence already stored");

        evidenceRecords[complaintId] = EvidenceRecord({
            evidenceHash: evidenceHash,
            timestamp: block.timestamp,
            exists: true
        });

        emit EvidenceStored(complaintId, evidenceHash, block.timestamp);
    }

    function getEvidence(uint256 complaintId)
        external
        view
        returns (bytes32 evidenceHash, uint256 timestamp, bool exists)
    {
        EvidenceRecord memory record = evidenceRecords[complaintId];
        return (record.evidenceHash, record.timestamp, record.exists);
    }
}
