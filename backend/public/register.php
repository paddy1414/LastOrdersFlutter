<?php
declare(strict_types=1);
require __DIR__ . '/../src/bootstrap.php';

serve(['POST' => function (): array {
    $firstName = textField('firstName', 100);
    $lastName = textField('lastName', 100);
    $email = strtolower(textField('email', 190));
    $password = textField('password', 72, trim: false);
    if (filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
        throw new ApiError(422, 'That email address is not valid.');
    }
    // bcrypt ignores everything after 72 bytes.
    if (strlen($password) < 8 || strlen($password) > 72) {
        throw new ApiError(422, 'Password must be 8 to 72 characters.');
    }
    try {
        query(
            'INSERT INTO users (first_name, last_name, email, password_hash) VALUES (?, ?, ?, ?)',
            [$firstName, $lastName, $email, password_hash($password, PASSWORD_BCRYPT)],
        );
    } catch (PDOException $e) {
        if ($e->getCode() === '23000') {
            throw new ApiError(409, 'That email address is already registered.');
        }
        throw $e;
    }
    return startSession([
        'id' => db()->lastInsertId(),
        'first_name' => $firstName,
        'last_name' => $lastName,
        'email' => $email,
    ]);
}]);
