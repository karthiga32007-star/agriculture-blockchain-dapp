const hre = require("hardhat");
const fs = require("fs");
const path = require("path");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying with:", deployer.address);

  const Agriculture = await hre.ethers.getContractFactory("Agriculture");
  const contract = await Agriculture.deploy();
  await contract.waitForDeployment();

  const address = await contract.getAddress();
  console.log("Agriculture deployed to:", address);

  // Write the address for the frontend
  const configPath = path.join(__dirname, "..", "frontend", "config.js");
  fs.writeFileSync(configPath, `const CONTRACT_ADDRESS = "${address}";\n`);
  console.log("Updated frontend/config.js");
}

main().catch((err) => {
  console.error(err);
  process.exitCode = 1;
});
