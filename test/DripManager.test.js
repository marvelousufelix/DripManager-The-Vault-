const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("DripManager", function () {
  let DripManager;
  let dripManager;
  let mockHub;
  let admin;
  let distributor;
  let other;
  const DRIPS_ID = 12345;

  beforeEach(async function () {
    [admin, distributor, other] = await ethers.getSigners();

    // Mock IDripsHub
    const MockHub = await ethers.getContractFactory("MockDripsHub");
    mockHub = await MockHub.deploy();

    DripManager = await ethers.getContractFactory("DripManager");
    dripManager = await DripManager.deploy(await mockHub.getAddress(), DRIPS_ID);
  });

  it("Should set the correct hub and account ID", async function () {
    expect(await dripManager.hub()).to.equal(await mockHub.getAddress());
    expect(await dripManager.dripAccountId()).to.equal(DRIPS_ID);
    expect(await dripManager.admin()).to.equal(admin.address);
  });

  it("Should allow harvesting funds", async function () {
    const token = await other.getAddress(); // Using address as dummy token
    await expect(dripManager.harvestStreamingFunds(token))
      .to.emit(dripManager, "FundsHarvested")
      .withArgs(token, 100); // Mock returns 100
  });

  it("Should restrict TidalDistributor setting to admin", async function () {
    await expect(dripManager.connect(other).setTidalDistributor(distributor.address))
      .to.be.revertedWithCustomError(dripManager, "OnlyAdmin");

    await dripManager.setTidalDistributor(distributor.address);
    expect(await dripManager.tidalDistributor()).to.equal(distributor.address);
  });
});
