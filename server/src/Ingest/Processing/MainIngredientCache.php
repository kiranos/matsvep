<?php

declare(strict_types=1);

namespace Matsvep\Ingest\Processing;

use PDO;

final class MainIngredientCache
{
    public function __construct(private readonly PDO $db)
    {
    }

    public function rebuild(): int
    {
        $this->db->prepare('DELETE FROM recipe_main_ingredient')->execute();
        $insert = $this->db->prepare('INSERT INTO recipe_main_ingredient (recipe_id, ingredients_by_position) '
            . 'SELECT r.id, COALESCE(main_lines.ingredients_by_position, JSON_OBJECT()) FROM recipe r '
            . 'LEFT JOIN (SELECT recipe_id, JSON_OBJECTAGG(position, ingredient_id) AS ingredients_by_position '
            . 'FROM recipe_ingredient WHERE is_main = TRUE AND ingredient_id IS NOT NULL '
            . 'GROUP BY recipe_id) main_lines ON main_lines.recipe_id = r.id');
        $insert->execute();
        return $insert->rowCount();
    }
}
