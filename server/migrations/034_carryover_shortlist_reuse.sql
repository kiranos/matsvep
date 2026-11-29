-- Pending and placed carry-overs are both included in the target plan.
-- Moving between those states changes presentation, not the candidate pool.
DROP TRIGGER tr_carryover_update;
CREATE TRIGGER tr_carryover_update AFTER UPDATE ON carryover
FOR EACH ROW UPDATE household SET state_version = state_version + 1,
    filter_version = filter_version + IF(
        NOT (OLD.recipe_id <=> NEW.recipe_id)
        OR NOT (OLD.target_week <=> NEW.target_week)
        OR NOT (OLD.target_part <=> NEW.target_part)
        OR (OLD.status IN ('pending', 'placed')) <> (NEW.status IN ('pending', 'placed')),
        1, 0
    ) WHERE id = NEW.household_id;
