<?php
declare(strict_types=1);
require __DIR__ . '/../src/bootstrap.php';

serve(['GET' => function (): array {
    $rows = query(
        'SELECT b.*, r.average, COALESCE(r.total, 0) AS total
         FROM bars b
         LEFT JOIN (SELECT bar_id, AVG(stars) AS average, COUNT(*) AS total
                    FROM ratings GROUP BY bar_id) r ON r.bar_id = b.id
         ORDER BY b.name',
    )->fetchAll();
    return ['bars' => array_map(fn (array $row): array => [
        'id' => (int) $row['id'],
        'name' => $row['name'],
        'address' => $row['address'],
        'latitude' => $row['latitude'] === null ? null : (float) $row['latitude'],
        'longitude' => $row['longitude'] === null ? null : (float) $row['longitude'],
        'phone' => $row['phone'],
        'openingHours' => $row['opening_hours'],
        'wheelchairAccessible' => (bool) $row['wheelchair_accessible'],
        'pictureUrl' => $row['picture_url'],
        'webUrl' => $row['web_url'],
        'averageRating' => $row['average'] === null ? null : (float) $row['average'],
        'ratingCount' => (int) $row['total'],
    ], $rows)];
}]);
