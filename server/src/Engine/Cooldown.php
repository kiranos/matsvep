<?php

declare(strict_types=1);

namespace Matsvep\Engine;

final class Cooldown
{
    public function __construct(private readonly EngineConfig $config)
    {
    }

    public function days(?int $lastCookedRating): int
    {
        $bucket = $lastCookedRating === 5 ? 5 : ($lastCookedRating === 3 ? 3 : 4);
        return $this->config->integer('cooldown.days.' . $bucket);
    }
}
