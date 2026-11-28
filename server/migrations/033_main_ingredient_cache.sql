CREATE TABLE recipe_main_ingredient (
    recipe_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
    ingredients_by_position JSON NOT NULL,
    CONSTRAINT fk_recipe_main_ingredient_recipe FOREIGN KEY (recipe_id)
        REFERENCES recipe (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_sv_0900_ai_ci;

INSERT INTO recipe_main_ingredient (recipe_id, ingredients_by_position)
SELECT r.id, COALESCE(main_lines.ingredients_by_position, JSON_OBJECT())
FROM recipe r
LEFT JOIN (
    SELECT recipe_id, JSON_OBJECTAGG(position, ingredient_id) AS ingredients_by_position
    FROM recipe_ingredient
    WHERE is_main = TRUE AND ingredient_id IS NOT NULL
    GROUP BY recipe_id
) main_lines ON main_lines.recipe_id = r.id;

CREATE TRIGGER tr_recipe_ingredient_main_cache_insert AFTER INSERT ON recipe_ingredient
FOR EACH ROW DELETE FROM recipe_main_ingredient WHERE recipe_id = NEW.recipe_id;

CREATE TRIGGER tr_recipe_ingredient_main_cache_update AFTER UPDATE ON recipe_ingredient
FOR EACH ROW DELETE FROM recipe_main_ingredient WHERE recipe_id IN (OLD.recipe_id, NEW.recipe_id);

CREATE TRIGGER tr_recipe_ingredient_main_cache_delete AFTER DELETE ON recipe_ingredient
FOR EACH ROW DELETE FROM recipe_main_ingredient WHERE recipe_id = OLD.recipe_id;
