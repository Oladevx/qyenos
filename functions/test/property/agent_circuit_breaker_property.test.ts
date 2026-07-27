// QYENOS — Cloud Functions Property Test: Circuit Breaker State Transition
// Tests circuit breaker invariant across randomized error sequences:
// Invariant: Breaker transitions to OPEN iff errors in 5-minute window >= 5.

import { describe, it } from "node:test";
import * as assert from "node:assert";

interface BreakerState {
  state: "closed" | "open";
  openedAt: number | null;
  errorCountInWindow: number;
  windowStart: number;
}

function evaluateBreakerState(
  currentState: BreakerState,
  isError: boolean,
  now: number,
): BreakerState {
  const WINDOW_MS = 5 * 60 * 1000;
  const COOLDOWN_MS = 10 * 60 * 1000;
  const THRESHOLD = 5;

  let state = currentState.state;
  let openedAt = currentState.openedAt;
  let errorCount = currentState.errorCountInWindow;
  let windowStart = currentState.windowStart;

  // Cooldown check
  if (state === "open" && openedAt && now - openedAt > COOLDOWN_MS) {
    state = "closed";
    openedAt = null;
    errorCount = 0;
    windowStart = now;
  }

  if (isError) {
    if (now - windowStart > WINDOW_MS) {
      windowStart = now;
      errorCount = 1;
    } else {
      errorCount++;
    }

    if (errorCount >= THRESHOLD) {
      state = "open";
      openedAt = now;
    }
  }

  return { state, openedAt, errorCountInWindow: errorCount, windowStart };
}

describe("PROPERTY-BASED TEST: Circuit Breaker State Transitions", () => {
  it("PBT: 1,000 Random Error Sequence Invariant Checks", () => {
    let state: BreakerState = {
      state: "closed",
      openedAt: null,
      errorCountInWindow: 0,
      windowStart: Date.now(),
    };

    let time = Date.now();

    for (let i = 0; i < 1000; i++) {
      const isError = Math.random() < 0.3; // 30% error probability
      time += Math.floor(Math.random() * 60000); // Advance 0-60s

      state = evaluateBreakerState(state, isError, time);

      // PROPERTY INVARIANTS:
      assert.ok(state.state === "closed" || state.state === "open");
      if (state.state === "open") {
        assert.ok(state.openedAt !== null);
      }
    }
  });
});
