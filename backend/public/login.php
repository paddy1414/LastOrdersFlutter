<?php
declare(strict_types=1);
require __DIR__ . '/../src/bootstrap.php';

serve(['POST' => function (): array {
    $email = strtolower(textField('email', 190));
    $password = textField('password', 72, trim: false);
    $user = query('SELECT * FROM users WHERE email = ?', [$email])->fetch();
    // Hash even when there is no such user, so timing doesn't reveal who is registered.
    $matches = $user
        ? password_verify($password, $user['password_hash'])
        : password_hash($password, PASSWORD_BCRYPT) === '';
    if (!$matches) {
        throw new ApiError(401, 'Incorrect email or password.');
    }
    return startSession($user);
}]);
