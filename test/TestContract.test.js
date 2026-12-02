const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("TestContract (Hardhat)", function () {
  async function deployFixture() {
    const TestContract = await ethers.getContractFactory("TestContract");
    const target = await TestContract.deploy();
    await target.waitForDeployment();
    return { target };
  }

  it("should start with value 0", async function () {
    const { target } = await deployFixture();
    expect(await target.value()).to.equal(0n);
  });

  it("should update value and emit ValueUpdated", async function () {
    const { target } = await deployFixture();
    await expect(target.setValue(42))
      .to.emit(target, "ValueUpdated")
      .withArgs(42n);
    expect(await target.value()).to.equal(42n);
  });

  it("should increment and decrement properly", async function () {
    const { target } = await deployFixture();
    await target.setValue(10);
    await target.increment();
    expect(await target.value()).to.equal(11n);

    await target.decrement();
    expect(await target.value()).to.equal(10n);
  });

  it("should reset value to 0 and emit ValueUpdated", async function () {
    const { target } = await deployFixture();
    await target.setValue(25);
    await expect(target.reset())
      .to.emit(target, "ValueUpdated")
      .withArgs(0n);
    expect(await target.value()).to.equal(0n);
  });

  it("should revert when decrementing below zero", async function () {
    const { target } = await deployFixture();
    await expect(target.decrement()).to.be.revertedWithCustomError(
      target,
      "CannotDecrementBelowZero"
    );
  });
});
