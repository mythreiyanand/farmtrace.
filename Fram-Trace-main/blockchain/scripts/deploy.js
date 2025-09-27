import { ethers } from "hardhat";

async function main() {
  const [deployer] = await ethers.getSigners();

  // Deploy contract
  const FoodTrace = await ethers.getContractFactory("FoodTrace");
  const contract = await FoodTrace.deploy();
  await contract.waitForDeployment(); // Changed from deployed() to waitForDeployment()
  console.log("FoodTrace deployed to:", await contract.getAddress()); // Changed from contract.address

  // Single QR / itemId
  const itemId = ethers.encodeBytes32String("ITEM123"); // Changed from utils.formatBytes32String
  const otp = "123456"; // simulated OTP

  // Generate OTP
  let tx = await contract.generateOTP(itemId, otp);
  await tx.wait();
  console.log("OTP generated:", otp);

  // Farmer submits data
  tx = await contract.addFarmer(itemId, JSON.stringify({
    cropName: "Mango",
    quantity: 50,
    harvestDate: "2025-09-18",
    geoImageHash: "QmIPFSHash",
    receiptId: "REC1234"
  }), otp);
  await tx.wait();
  console.log("Farmer record added");

  // Logistics submits data
  tx = await contract.addRecord(itemId, JSON.stringify({
    vehicleNumber: "MH12AB1234",
    temperature: 5,
    timestamp: "2025-09-19T10:00:00Z"
  }), otp);
  await tx.wait();
  console.log("Logistics record added");

  // Distributor submits data
  tx = await contract.addRecord(itemId, JSON.stringify({
    quantityReceived: 50,
    storageLocation: "Warehouse A",
    timestamp: "2025-09-19T14:00:00Z"
  }), otp);
  await tx.wait();
  console.log("Distributor record added");

  // Retailer submits data
  tx = await contract.addRecord(itemId, JSON.stringify({
    quantityReceived: 20,
    storeLocation: "Retailer X",
    timestamp: "2025-09-20T09:00:00Z"
  }), otp);
  await tx.wait();
  console.log("Retailer record added");

  // Fetch full history
  const history = await contract.getHistory(itemId);
  console.log("\nFull history (latest → first):");

  for (const h of history) {
    const [data, prev] = await contract.getRecord(h);
    console.log("Hash:", h);
    console.log("PrevHash:", prev);
    console.log("Data:", data);
    console.log("----------------------------");
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});