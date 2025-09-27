// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract FoodTrace {

    struct Record {
        string jsonData;
        bytes32 prevHash;
    }

    mapping(bytes32 => Record) public records;       // hash → record
    mapping(bytes32 => bytes32) public latestHash;  // itemId → latest record
    mapping(bytes32 => string) private otps;        // itemId → OTP for simulation

    // Generate OTP for an item (off-chain would normally generate securely)
    function generateOTP(bytes32 itemId, string memory otp) public {
        otps[itemId] = otp;
    }

    // Verify OTP
    function verifyOTP(bytes32 itemId, string memory otp) private view returns(bool) {
        return (keccak256(bytes(otps[itemId])) == keccak256(bytes(otp)));
    }

    // Create initial farmer record
    function addFarmer(bytes32 itemId, string memory jsonData, string memory otp) public {
        require(verifyOTP(itemId, otp), "Invalid OTP");
        bytes32 farmerHash = keccak256(abi.encode(jsonData, bytes32(0)));
        records[farmerHash] = Record(jsonData, bytes32(0));
        latestHash[itemId] = farmerHash;
    }

    // Add logistics, distributor, or retailer data
    function addRecord(bytes32 itemId, string memory jsonData, string memory otp) public {
        require(verifyOTP(itemId, otp), "Invalid OTP");
        bytes32 prevHash = latestHash[itemId];
        require(prevHash != bytes32(0), "Item not found");
        bytes32 newHash = keccak256(abi.encode(jsonData, prevHash));
        records[newHash] = Record(jsonData, prevHash);
        latestHash[itemId] = newHash;
    }

    // Fetch full history hashes (latest → first)
    function getHistory(bytes32 itemId) public view returns (bytes32[] memory) {
        uint maxRecords = 100;                   // maximum steps
        bytes32[] memory tempHistory = new bytes32[](maxRecords);
        bytes32 current = latestHash[itemId];
        uint count = 0;

        while(current != bytes32(0) && count < maxRecords){
            tempHistory[count] = current;
            current = records[current].prevHash;
            count++;
        }

        // trim array to actual size
        bytes32[] memory history = new bytes32[](count);
        for(uint i = 0; i < count; i++){
            history[i] = tempHistory[i];
        }

        return history;
    }

    // Get JSON data for a hash
    function getRecord(bytes32 hash) public view returns (string memory, bytes32) {
        Record memory r = records[hash];
        return (r.jsonData, r.prevHash);
    }
}