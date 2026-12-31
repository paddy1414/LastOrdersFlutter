<?php
// End-to-end checks against a running server that uses a throwaway database
// loaded with schema.sql and sample_data.sql.
// Usage: php backend/tests/api_test.php http://127.0.0.1:8080
declare(strict_types=1);

$base = rtrim($argv[1] ?? 'http://127.0.0.1:8080', '/');
$failures = 0;

function call(string $method, string $path, ?array $body = null, ?string $token = null): array
{
    global $base;
    $headers = ['Content-Type: application/json'];
    if ($token !== null) {
        $headers[] = "Authorization: Bearer $token";
    }
    $raw = file_get_contents("$base/$path", false, stream_context_create(['http' => [
        'method' => $method,
        'header' => $headers,
        'content' => $body === null ? '' : json_encode($body),
        'ignore_errors' => true,
    ]]));
    preg_match('/ (\d{3})/', http_get_last_response_headers()[0], $match);
    return [(int) $match[1], json_decode((string) $raw, true)];
}

function check(string $what, bool $ok): void
{
    global $failures;
    echo $ok ? 'ok   ' : 'FAIL ', $what, "\n";
    $failures += $ok ? 0 : 1;
}

$run = bin2hex(random_bytes(4));
$new = fn (string $name): array => [
    'firstName' => $name, 'lastName' => "O'Tester", 'email' => "$name-$run@example.com", 'password' => 'correct horse',
];

[$status, $anna] = call('POST', 'register.php', $new('anna'));
check('register', $status === 200 && strlen($anna['token']) === 64);
[$status, $ben] = call('POST', 'register.php', $new('ben'));
check('register a second user', $status === 200);
check('duplicate email is refused', call('POST', 'register.php', $new('anna'))[0] === 409);
check('short password is refused', call('POST', 'register.php', ['password' => 'short'] + $new('cat'))[0] === 422);
check('bad email is refused', call('POST', 'register.php', ['email' => 'nope'] + $new('cat'))[0] === 422);
check('wrong password is refused', call('POST', 'login.php', ['email' => "anna-$run@example.com", 'password' => 'wrong'])[0] === 401);
check('unknown user is refused', call('POST', 'login.php', ['email' => "x-$run@example.com", 'password' => 'wrong'])[0] === 401);
[$status, $login] = call('POST', 'login.php', ['email' => "ANNA-$run@example.com", 'password' => 'correct horse']);
check('login ignores email case', $status === 200 && $login['user']['firstName'] === 'anna');
check('malformed JSON is a 400', call('POST', 'login.php')[0] === 400);
check('wrong method is a 405', call('GET', 'login.php')[0] === 405);

[$status, $bars] = call('GET', 'bars.php');
check('bars are listed', $status === 200 && count($bars['bars']) >= 1);
$bar = $bars['bars'][0]['id'];
check('unrated bar has a null average', $bars['bars'][0]['averageRating'] === null);

[$status, $comments] = call('GET', "comments.php?barId=$bar");
check('a bar with no comments returns an empty list', $status === 200 && $comments['comments'] === []);
check('commenting needs a login', call('POST', "comments.php?barId=$bar", ['text' => 'hi'])[0] === 401);
check('a made-up token is refused', call('POST', "comments.php?barId=$bar", ['text' => 'hi'], str_repeat('a', 64))[0] === 401);
$text = "It's grand 🍺'); DROP TABLE comments; --";
check('comment', call('POST', "comments.php?barId=$bar", ['text' => 'first'], $anna['token'])[0] === 200);
call('POST', "comments.php?barId=$bar", ['text' => $text, 'userId' => $ben['user']['id']], $anna['token']);
[, $comments] = call('GET', "comments.php?barId=$bar");
check('commenting again replaces, text intact, author from token', $comments['comments'] === [['author' => "anna O'Tester", 'text' => $text]]);
check('empty comment is refused', call('POST', "comments.php?barId=$bar", ['text' => '  '], $anna['token'])[0] === 422);
check('SQL in barId is refused', call('GET', 'comments.php?barId=' . urlencode("1' OR '1'='1"))[0] === 422);
check('unknown bar is a 404', call('GET', 'comments.php?barId=999999')[0] === 404);

check('rating needs a login', call('POST', "ratings.php?barId=$bar", ['stars' => 5])[0] === 401);
check('rating out of range is refused', call('POST', "ratings.php?barId=$bar", ['stars' => 6], $anna['token'])[0] === 422);
call('POST', "ratings.php?barId=$bar", ['stars' => 1], $anna['token']);
call('POST', "ratings.php?barId=$bar", ['stars' => 4], $ben['token']);
[, $rating] = call('POST', "ratings.php?barId=$bar", ['stars' => 5], $anna['token']);
check('re-rating replaces the old rating', $rating === ['averageRating' => 4.5, 'ratingCount' => 2]);

check('logout', call('POST', 'logout.php', null, $anna['token'])[0] === 200);
check('token is dead after logout', call('POST', "ratings.php?barId=$bar", ['stars' => 5], $anna['token'])[0] === 401);
check('other session survives', call('POST', "ratings.php?barId=$bar", ['stars' => 5], $login['token'])[0] === 200);

echo $failures === 0 ? "\nAll passed\n" : "\n$failures failed\n";
exit($failures === 0 ? 0 : 1);
