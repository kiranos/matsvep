<?php

declare(strict_types=1);

namespace Matsvep\Simulator;

use DateTimeImmutable;
use Matsvep\Engine\Cooldown;
use Matsvep\Engine\EngineConfig;

final class CooldownReport
{
    public function __construct(private readonly EngineConfig $config)
    {
    }

    /** @param list<array{date: string, recipe_id: int, group_id: int, rating: ?int, placed_carryover: bool}> $meals
     *  @return array{cooldown_violations: int, distinct_recipes_cooked: int, distinct_dish_groups_cooked: int}
     */
    public function summarize(array $meals): array
    {
        /** @var array<int, array{date: DateTimeImmutable, rating: ?int}> $lastCooked */
        $lastCooked = [];
        $recipes = [];
        $groups = [];
        $violations = 0;
        foreach ($meals as $meal) {
            $group = $meal['group_id'];
            $date = new DateTimeImmutable($meal['date']);
            if (!$meal['placed_carryover'] && isset($lastCooked[$group])) {
                $days = $lastCooked[$group]['date']->diff($date)->days;
                if ($days < (new Cooldown($this->config))->days($lastCooked[$group]['rating'])) {
                    $violations++;
                }
            }
            $lastCooked[$group] = ['date' => $date, 'rating' => $meal['rating']];
            $recipes[$meal['recipe_id']] = true;
            $groups[$group] = true;
        }
        return ['cooldown_violations' => $violations,
            'distinct_recipes_cooked' => count($recipes),
            'distinct_dish_groups_cooked' => count($groups)];
    }
}
