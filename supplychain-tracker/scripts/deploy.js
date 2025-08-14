const { ethers } = require("hardhat");
async function main() {
const [deployer] = await ethers.getSigners();
console.log("Deploying with:", deployer.address);
const SupplyChain = await ethers.getContractFactory("SupplyChain");
const sc = await SupplyChain.deploy(deployer.address); // deployer is admin
await sc.waitForDeployment();
console.log("SupplyChain deployed to:", await sc.getAddress());
}
main().catch((e) => {
console.error(e);
process.exit(1);
});