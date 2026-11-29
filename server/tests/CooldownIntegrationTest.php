<?php

declare(strict_types=1);

namespace Matsvep\Tests;

use DateTimeImmutable;
use Matsvep\Database\MigrationRunner;
use Matsvep\Engine\EngineConfig;
use Matsvep\Engine\PlanCandidateRepository;
use PDO;
use PHPUnit\Framework\TestCase;
use RuntimeException;

final class CooldownIntegrationTest extends TestCase
{
    public function testLatestCookedSiblingRatingControlsTheWholeGroup(): void
    {
        $path = __DIR__ . '/../.env.testing';
        if (!is_file($path)) {
            if (getenv('CI') !== false) {
                self::fail('CI requires .env.testing for cooldown integration tests.');
            }
            self::markTestSkipped('Configure .env.testing for cooldown integration tests.');
        }
        $settings = parse_ini_file($path, false, INI_SCANNER_RAW);
        if (!is_array($settings)) {
            throw new RuntimeException('Invalid test database configuration.');
        }
        foreach (['DB_HOST', 'DB_PORT', 'DB_NAME', 'DB_USER', 'DB_PASSWORD'] as $key) {
            if (!is_string($settings[$key] ?? null)) {
                throw new RuntimeException('Invalid test database configuration.');
            }
        }
        if (preg_match('/^[A-Za-z0-9_]+$/', $settings['DB_NAME']) !== 1) {
            throw new RuntimeException('Invalid test database prefix.');
        }
        $name = $settings['DB_NAME'] . '_' . bin2hex(random_bytes(6));
        $dsn = sprintf('mysql:host=%s;port=%s;charset=utf8mb4', $settings['DB_HOST'], $settings['DB_PORT']);
        $root = new PDO($dsn, $settings['DB_USER'], $settings['DB_PASSWORD'], [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
        $root->prepare("CREATE DATABASE `$name` CHARACTER SET utf8mb4 COLLATE utf8mb4_sv_0900_ai_ci")->execute();
        try {
            $db = new PDO($dsn . ';dbname=' . $name, $settings['DB_USER'], $settings['DB_PASSWORD'], [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_EMULATE_PREPARES => false,
                \Pdo\Mysql::ATTR_MULTI_STATEMENTS => false,
            ]);
            (new MigrationRunner($db, __DIR__ . '/../migrations', $name))->run();
            $db->prepare('INSERT INTO household (name) VALUES (?)')->execute(['Cooldown test']);
            $householdId = (int) $db->lastInsertId();
            $db->prepare('INSERT INTO dish_group (core_name) VALUES (?)')->execute(['Shared dish']);
            $groupId = (int) $db->lastInsertId();
            $source = $db->prepare("SELECT id FROM source WHERE adapter = 'koket'");
            $source->execute();
            $sourceId = (int) $source->fetchColumn();
            $recipe = $db->prepare('INSERT INTO recipe (source_id, url, title, active, '
                . 'is_dinner_candidate, dish_group_id) VALUES (?, ?, ?, TRUE, TRUE, ?)');
            for ($id = 1; $id <= 3; $id++) {
                $recipe->execute([$sourceId, 'https://example.test/cooldown-' . $id,
                    'Synthetic dish ' . $id, $groupId]);
            }
            $library = $db->prepare('INSERT INTO household_recipe '
                . '(household_id, recipe_id, rating, rating_source, rated_at, last_cooked_at) '
                . "VALUES (?, ?, ?, 'user', ?, ?)");
            $library->execute([$householdId, 1, 3, '2026-10-30 12:00:00', '2026-10-30 18:00:00']);
            $library->execute([$householdId, 2, 5, '2026-11-09 12:00:00', '2026-11-09 18:00:00']);
            $library->execute([$householdId, 3, 3, '2026-11-10 12:00:00', null]);
            $repository = new PlanCandidateRepository($db, EngineConfig::fromDatabase($db));
            $today = new DateTimeImmutable('2026-11-29');
            $available = $repository->load($householdId, $today, false);
            $sibling = array_values(array_filter($available, static fn ($candidate): bool => $candidate->id === 3));
            self::assertCount(1, $sibling);
            self::assertTrue($sibling[0]->eligible);
            self::assertSame(5, $sibling[0]->lastCookedRating);
            self::assertSame(20, $sibling[0]->daysSinceGroupCooked);

            $db->prepare('UPDATE household_recipe SET rating = 3 WHERE household_id = ? AND recipe_id = 2')
                ->execute([$householdId]);
            self::assertSame([], $repository->load($householdId, $today, false));
            $context = $repository->load($householdId, $today, false, [3]);
            self::assertCount(1, $context);
            self::assertFalse($context[0]->eligible);
            self::assertSame(3, $context[0]->lastCookedRating);
        } finally {
            $root->prepare("DROP DATABASE `$name`")->execute();
        }
    }
}
