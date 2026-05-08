const hre = require("hardhat");

async function main() {
  const HUB_ADDRESS = "0x..."; // Replace with official Drips Hub address
  const DRIPS_ID = 0; // Replace with your project Drips ID

  const DripManager = await hre.ethers.getContractFactory("DripManager");
  const dripManager = await DripManager.deploy(HUB_ADDRESS, DRIPS_ID);

  await dripManager.waitForDeployment();

  console.log(`DripManager deployed to: ${await dripManager.getAddress()}`);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
