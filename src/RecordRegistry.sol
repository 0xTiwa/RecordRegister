// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

// Users can call record() to store their name, address, and timestamp.
// The contract owner (admin) can call setExpiry() once.
// Once expiry is set, no one can call record() again.
// Use necessary public and view functions.
contract RecordRegistry is Ownable, ReentrancyGuard {
   
    error RecordingDisabled();
    error NameCannotBeEmpty();
    error AlreadyRecorded();
    error ExpiryAlreadySet();

    constructor(address initialOwner) Ownable(initialOwner) {}

    // Each record contains a name, user address, and timestamp
    struct Record {
        string name;
        address user;
        uint256 timestamp;
    }

    // mapping of user address => Record
    mapping(address => Record) private _records;

    // list of all recorder addresses
    address[] private _recorders;

    bool public expirySet;

    event Recorded(address indexed user, string name, uint256 timestamp);

    event ExpirySet(address indexed owner);

    // Allows a user to record their name, address, and timestamp
    function record(string calldata name) external nonReentrant {
        if (expirySet) revert RecordingDisabled();

        if (bytes(name).length == 0) revert NameCannotBeEmpty();

        if (_records[msg.sender].timestamp != 0) revert AlreadyRecorded();

        _records[msg.sender] = Record({
            name: name,
            user: msg.sender,
            timestamp: block.timestamp
        });

        _recorders.push(msg.sender);

        emit Recorded(msg.sender, name, block.timestamp);
    }

    // Allows the admin to set the expiry.
    function setExpiry() external onlyOwner {
        if (expirySet) revert ExpiryAlreadySet();
        expirySet = true;

        emit ExpirySet(msg.sender);
    }

    // Returns whether an address has already recorded
    function hasRecorded(address _addr) external view returns (bool) {
        return _records[_addr].timestamp != 0;
    }

    // Returns the record for a specific address
    function getRecord(address _addr) external view returns (string memory name, address user, uint256 timestamp) {
        Record storage r = _records[_addr];
        return (r.name, r.user, r.timestamp);
    }

    // Returns total number of unique recorders
    function totalRecorders() external view returns (uint256) {
        return _recorders.length;
    }
}
