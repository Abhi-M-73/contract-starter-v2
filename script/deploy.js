const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deploying with account:", deployer.address);

  const TestContract = await ethers.getContractFactory("TestContract");
  const target = await TestContract.deploy();
  await target.waitForDeployment();

  console.log("TestContract deployed to:", await target.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
