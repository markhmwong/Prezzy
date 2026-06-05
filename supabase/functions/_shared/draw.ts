// Constrained Secret Santa draw. Mirrors the feasibility logic in the iOS app's
// DrawPlanner.swift, but here it also produces the actual assignment because the
// draw is computed server-side so the organiser never sees it.

export type ForbiddenPair = [number, number];

export interface DrawResult {
  ok: boolean;
  /** assignment[i] = index of the person that giver i draws (only when ok). */
  assignment?: number[];
  reason?: "too_few" | "participant_has_no_giftee" | "no_complete_assignment";
  /** Index of the offending participant, when reason is participant_has_no_giftee. */
  index?: number;
}

export const MIN_PARTICIPANTS = 3;

/** Builds, for each giver, the set of receivers they may draw. */
function allowedReceivers(n: number, forbidden: ForbiddenPair[]): Set<number>[] {
  const allowed = Array.from({ length: n }, (_, giver) => {
    const s = new Set<number>();
    for (let r = 0; r < n; r++) if (r !== giver) s.add(r);
    return s;
  });
  for (const [a, b] of forbidden) {
    allowed[a]?.delete(b);
    allowed[b]?.delete(a);
  }
  return allowed;
}

/**
 * Finds a valid assignment (a bijection giver→receiver) respecting the allowed
 * sets, choosing the most-constrained giver first to prune fast. Randomises
 * receiver order so repeated draws differ. Returns null if none exists.
 */
function findAssignment(n: number, allowed: Set<number>[]): number[] | null {
  const assignment = new Array<number>(n).fill(-1);
  const taken = new Array<boolean>(n).fill(false);
  const assigned = new Array<boolean>(n).fill(false);

  const shuffle = <T>(arr: T[]): T[] => {
    for (let i = arr.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [arr[i], arr[j]] = [arr[j], arr[i]];
    }
    return arr;
  };

  const nextGiver = (): number => {
    let best = -1;
    let bestOptions = Number.MAX_SAFE_INTEGER;
    for (let giver = 0; giver < n; giver++) {
      if (assigned[giver]) continue;
      let options = 0;
      for (const r of allowed[giver]) if (!taken[r]) options++;
      if (options < bestOptions) {
        bestOptions = options;
        best = giver;
      }
    }
    return best;
  };

  const backtrack = (remaining: number): boolean => {
    if (remaining === 0) return true;
    const giver = nextGiver();
    if (giver === -1) return false;
    assigned[giver] = true;
    const receivers = shuffle([...allowed[giver]].filter((r) => !taken[r]));
    for (const receiver of receivers) {
      assignment[giver] = receiver;
      taken[receiver] = true;
      if (backtrack(remaining - 1)) return true;
      taken[receiver] = false;
      assignment[giver] = -1;
    }
    assigned[giver] = false;
    return false;
  };

  return backtrack(n) ? assignment : null;
}

export function runDraw(n: number, forbidden: ForbiddenPair[]): DrawResult {
  if (n < MIN_PARTICIPANTS) return { ok: false, reason: "too_few" };

  const allowed = allowedReceivers(n, forbidden);
  for (let giver = 0; giver < n; giver++) {
    if (allowed[giver].size === 0) {
      return { ok: false, reason: "participant_has_no_giftee", index: giver };
    }
  }

  const assignment = findAssignment(n, allowed);
  return assignment
    ? { ok: true, assignment }
    : { ok: false, reason: "no_complete_assignment" };
}
