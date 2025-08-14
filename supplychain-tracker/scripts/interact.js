require("dotenv").config();
const { ethers } = require("hardhat");

async function main() {
    const admin = process.env.ADMIN_ADDRESS;
    if (!admin) {
        throw new Error("Set ADMIN_ADDRESS in .env");
    }

    console.log("Deploying contract with admin:", admin);

    const SupplyChain = await ethers.getContractFactory("SupplyChain");
    const supplyChain = await SupplyChain.deploy(admin);
    await supplyChain.waitForDeployment();

    const address = await supplyChain.getAddress();
    console.log("Contract deployed to:", address);

    // Example interaction: create an item
    // This will fail unless the admin grants you the MANUFACTURER_ROLE
    /*
    const tx = await supplyChain.createItem(
        ethers.id("item123"), 
        "Laptop", 
        admin
    );
    await tx.wait();
    console.log("Item created.");
    */
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
