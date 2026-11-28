# Main ingredient lookup

The production read-only plan benchmark loaded main ingredients from a table with about 485,000 ingredient lines. Its ingredient query took about 580 ms of a 944 ms full plan.

Add a covering `recipe_ingredient` index on `(is_main, recipe_id, ingredient_id, position)` in a new migration. This lets MySQL inspect main lines through the index without reading every full ingredient row. Keep ingredient ordering and scoring unchanged. The throwaway benchmark now generates 13 lines per recipe, with three marked main, and records `EXPLAIN` with the new index temporarily invisible and visible. The production operator will rerun the read-only benchmark after deployment. If the index does not meet the generated full-plan target, materialise per-recipe main ingredients during recipe processing in a follow-up change.
