const { ethers } = require("hardhat");

async function main() {

  const [deployer] = await ethers.getSigners();

  const AuthorizationManager =
    await ethers.getContractFactory("AuthorizationManager");

  const auth = await AuthorizationManager.deploy(deployer.address);
  await auth.waitForDeployment();

  const SecureVault =
    await ethers.getContractFactory("SecureVault");

  const vault = await SecureVault.deploy(
    await auth.getAddress()
  );

  await vault.waitForDeployment();

  console.log("Network:", (await ethers.provider.getNetwork()).chainId);
  console.log("AuthorizationManager:", await auth.getAddress());
  console.log("SecureVault:", await vault.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
