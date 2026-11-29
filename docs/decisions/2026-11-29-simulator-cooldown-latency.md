# Simulator cache and cooldown latency

The production read-only plan benchmark uses the derived main-ingredient cache, but the simulator copied only the source ingredient lines. Its empty cache made every simulated plan use the fallback query. Rebuild the cache inside the throwaway catalogue copy transaction and include that time in the reported copy duration.

The candidate query previously checked cooked history with a correlated `NOT EXISTS` for every recipe. Read each household's most recent cooked recipe per dish group once, then remove groups still inside their cooldown before loading tags and ingredients. The cooldown length comes from that most recent cooked recipe's rating; unrated means 4★. Keep explicit fixed-slot and carry-over context but mark it ineligible when blocked. Use this same rule in filtering, Due scoring, the simulator's choice audit and cooldown report.

The generated database benchmark now includes a 60-cook history scenario in CI. The simulator reports shortlist rebuild and reuse counts and timings by policy for plan and deck calls, so latency can be compared with invalidation frequency. Cook-time rating snapshots for historical report accuracy remain a separate future change.
