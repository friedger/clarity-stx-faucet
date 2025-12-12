
import { describe, expect, it } from "vitest";
import { Cl } from "@stacks/transactions";

const accounts = simnet.getAccounts();
const deployer = accounts.get("deployer")!;
const wallet1 = accounts.get("wallet_1")!;

const contractName = "stx-faucet";
const oneStx = 1_000_000; // 1 STX in microSTX

describe("stx-faucet contract", () => {

  describe("admin-update-sbtc-to-stx-ratio", () => {
    it("allows the faucet provider to update the ratio", () => {
      const newRatio = 500;
      const { result, events } = simnet.callPublicFn(
        contractName,
        "admin-update-sbtc-to-stx-ratio",
        [Cl.uint(newRatio)],
        deployer
      );

      expect(result).toBeOk(Cl.uint(newRatio));
      // Check that a print event was emitted
      expect(events).toContainEqual(
        expect.objectContaining({
          event: "print_event",
        })
      );
    });

    it("rejects non-admin callers", () => {
      const newRatio = 500;
      const { result } = simnet.callPublicFn(
        contractName,
        "admin-update-sbtc-to-stx-ratio",
        [Cl.uint(newRatio)],
        wallet1
      );

      expect(result).toBeErr(Cl.uint(401));
    });
  });

  describe("admin-sweep-faucet", () => {
    it("allows the faucet provider to sweep funds", () => {
      // First, fund the contract with STX
      const contractAddress = `${deployer}.${contractName}`;
      const fundAmount = 10 * oneStx;

      simnet.transferSTX(fundAmount, contractAddress, deployer);

      // Sweep the faucet
      const { result, events } = simnet.callPublicFn(
        contractName,
        "admin-sweep-faucet",
        [],
        deployer
      );

      expect(result).toBeOk(Cl.bool(true));
      // Check that STX was transferred back
      expect(events).toContainEqual(
        expect.objectContaining({
          event: "stx_transfer_event",
          data: expect.objectContaining({
            sender: contractAddress,
            recipient: deployer,
          }),
        })
      );
    });

    it("rejects non-admin callers", () => {
      const { result } = simnet.callPublicFn(
        contractName,
        "admin-sweep-faucet",
        [],
        wallet1
      );

      expect(result).toBeErr(Cl.uint(401));
    });
  });
});
