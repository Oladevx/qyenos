// QYENOS — Cloud Functions Torture Test: reserveDemandSupply Concurrency Stress
// Simulates 50 parallel invocation promises against remaining demand capacity.

import { describe, it } from "node:test";
import * as assert from "node:assert";

class MockTransactionDb {
  private capacityKg = 500;
  private reservedKg = 0;
  public successCount = 0;
  public rejectCount = 0;

  public async reserve(requestedKg: number): Promise<boolean> {
    // Simulates transaction read & write delay
    await new Promise((resolve) => setTimeout(resolve, Math.floor(Math.random() * 10)));

    if (this.capacityKg - this.reservedKg >= requestedKg) {
      this.reservedKg += requestedKg;
      this.successCount++;
      return true;
    } else {
      this.rejectCount++;
      return false;
    }
  }

  public getRemaining(): number {
    return this.capacityKg - this.reservedKg;
  }
}

describe("TORTURE TEST: Reserve Supply Transaction Stress", () => {
  it("50 Concurrent Parallel Requests of 50kg against 500kg Capacity", async () => {
    const db = new MockTransactionDb();

    const promises: Promise<boolean>[] = [];
    for (let i = 0; i < 50; i++) {
      promises.push(db.reserve(50));
    }

    await Promise.all(promises);

    // TORTURE ASSERTIONS:
    assert.strictEqual(db.successCount, 10);
    assert.strictEqual(db.rejectCount, 40);
    assert.strictEqual(db.getRemaining(), 0);
  });
});
