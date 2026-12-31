<?php
declare(strict_types=1);

ini_set('display_errors', '0');

const SESSION_DAYS = 30;

final class ApiError extends Exception
{
    public function __construct(public readonly int $status, string $message)
    {
        parent::__construct($message);
    }
}

/** Runs the handler for the request method and writes its result as JSON. */
function serve(array $handlers): void
{
    try {
        $method = $_SERVER['REQUEST_METHOD'];
        if (!isset($handlers[$method])) {
            header('Allow: ' . implode(', ', array_keys($handlers)));
            throw new ApiError(405, 'Method not allowed.');
        }
        respond(200, $handlers[$method]());
    } catch (ApiError $e) {
        respond($e->status, ['error' => $e->getMessage()]);
    } catch (Throwable $e) {
        error_log((string) $e);
        respond(500, ['error' => 'Something went wrong on the server.']);
    }
}

function respond(int $status, array $body): void
{
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
    echo json_encode($body, JSON_THROW_ON_ERROR | JSON_INVALID_UTF8_SUBSTITUTE);
}

function setting(string $name, string $default = ''): string
{
    static $file = null;
    $path = __DIR__ . '/../config.php';
    $file ??= is_file($path) ? require $path : [];
    $env = getenv($name);
    return $env !== false ? $env : (string) ($file[$name] ?? $default);
}

function db(): PDO
{
    static $pdo = null;
    return $pdo ??= new PDO(
        sprintf(
            'mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
            setting('DB_HOST', '127.0.0.1'),
            setting('DB_PORT', '3306'),
            setting('DB_NAME', 'lastorders'),
        ),
        setting('DB_USER'),
        setting('DB_PASSWORD'),
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ],
    );
}

function query(string $sql, array $params = []): PDOStatement
{
    $statement = db()->prepare($sql);
    $statement->execute($params);
    return $statement;
}

/** A required text field from the JSON request body. */
function textField(string $name, int $maxLength, bool $trim = true): string
{
    $value = body()[$name] ?? null;
    if (!is_string($value) || preg_match('//u', $value) !== 1) {
        throw new ApiError(422, "$name is required.");
    }
    $value = $trim ? trim($value) : $value;
    if ($value === '') {
        throw new ApiError(422, "$name is required.");
    }
    if (preg_match_all('/./us', $value) > $maxLength) {
        throw new ApiError(422, "$name must be at most $maxLength characters.");
    }
    return $value;
}

function body(): array
{
    static $body = null;
    if ($body === null) {
        $body = json_decode((string) file_get_contents('php://input'), true);
        if (!is_array($body)) {
            $body = null;
            throw new ApiError(400, 'Expected a JSON object.');
        }
    }
    return $body;
}

function bearerToken(): string
{
    $header = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
    if (preg_match('/^Bearer ([0-9a-f]{64})$/', $header, $match) !== 1) {
        throw new ApiError(401, 'Please log in.');
    }
    return $match[1];
}

/** The id of the logged-in user. Never taken from the request body. */
function requireUserId(): int
{
    $id = query(
        'SELECT user_id FROM sessions WHERE token_hash = ? AND expires_at > UTC_TIMESTAMP()',
        [hash('sha256', bearerToken())],
    )->fetchColumn();
    if ($id === false) {
        throw new ApiError(401, 'Your session has expired. Please log in again.');
    }
    return (int) $id;
}

/** Starts a session and returns the login response. */
function startSession(array $user): array
{
    query('DELETE FROM sessions WHERE expires_at <= UTC_TIMESTAMP()');
    $token = bin2hex(random_bytes(32));
    query(
        'INSERT INTO sessions (token_hash, user_id, expires_at)
         VALUES (?, ?, UTC_TIMESTAMP() + INTERVAL ' . SESSION_DAYS . ' DAY)',
        [hash('sha256', $token), $user['id']],
    );
    return [
        'token' => $token,
        'user' => [
            'id' => (int) $user['id'],
            'firstName' => $user['first_name'],
            'lastName' => $user['last_name'],
            'email' => $user['email'],
        ],
    ];
}

/** The bar named by ?barId=, checked to exist. */
function requireBarId(): int
{
    $id = filter_input(INPUT_GET, 'barId', FILTER_VALIDATE_INT);
    if (!is_int($id)) {
        throw new ApiError(422, 'barId is required.');
    }
    if (query('SELECT 1 FROM bars WHERE id = ?', [$id])->fetchColumn() === false) {
        throw new ApiError(404, 'That bar does not exist.');
    }
    return $id;
}
