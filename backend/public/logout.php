<?php
declare(strict_types=1);
require __DIR__ . '/../src/bootstrap.php';

serve(['POST' => function (): array {
    query('DELETE FROM sessions WHERE token_hash = ?', [hash('sha256', bearerToken())]);
    return ['ok' => true];
}]);
