<?php
declare(strict_types=1);
require __DIR__ . '/../src/bootstrap.php';

serve(['POST' => function (): array {
    $userId = requireUserId();
    $barId = requireBarId();
    $stars = body()['stars'] ?? null;
    if (!is_int($stars) || $stars < 1 || $stars > 5) {
        throw new ApiError(422, 'stars must be a whole number from 1 to 5.');
    }
    query(
        'INSERT INTO ratings (bar_id, user_id, stars) VALUES (?, ?, ?)
         ON DUPLICATE KEY UPDATE stars = VALUES(stars)',
        [$barId, $userId, $stars],
    );
    $row = query('SELECT AVG(stars) AS average, COUNT(*) AS total FROM ratings WHERE bar_id = ?', [$barId])->fetch();
    return ['averageRating' => (float) $row['average'], 'ratingCount' => (int) $row['total']];
}]);
