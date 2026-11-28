ALTER TABLE recipe_ingredient
    ADD KEY ix_recipe_ingredient_main_lookup (is_main, recipe_id, ingredient_id, position);
