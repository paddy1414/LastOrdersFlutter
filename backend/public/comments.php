<?php
declare(strict_types=1);
require __DIR__ . '/../src/bootstrap.php';

serve([
    'GET' => function (): array {
        $rows = query(
            'SELECT u.first_name, u.last_name, c.body
             FROM comments c JOIN users u ON u.id = c.user_id
             WHERE c.bar_id = ? ORDER BY c.updated_at DESC, c.user_id DESC',
            [requireBarId()],
        )->fetchAll();
        return ['comments' => array_map(fn (array $row): array => [
            'author' => $row['first_name'] . ' ' . $row['last_name'],
            'text' => $row['body'],
        ], $rows)];
    },
    'POST' => function (): array {
        $userId = requireUserId();
        query(
            'INSERT INTO comments (bar_id, user_id, body) VALUES (?, ?, ?)
             ON DUPLICATE KEY UPDATE body = VALUES(body)',
            [requireBarId(), $userId, textField('text', 1000)],
        );
        return ['ok' => true];
    },
]);
