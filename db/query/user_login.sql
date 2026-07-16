-- name: CreateUserLogin :one
INSERT INTO user_logins (
  user_id, machine_id, last_refreshed_at, error, two_factor_type, two_factor_authenticated
) VALUES (
  $1, $2, $3, $4, $5, $6
) RETURNING *;

-- name: GetUserLogin :one
SELECT * FROM user_logins
WHERE id = $1 LIMIT 1;

-- name: GetLatestUserLoginByUserId :one
SELECT * FROM user_logins
WHERE user_id = $1 ORDER BY created_at DESC LIMIT 1;

-- name: ListUserLogins :many
SELECT * FROM user_logins
WHERE
  (sqlc.narg(user_id)::bigint IS NULL OR user_id = sqlc.narg(user_id))
  AND (sqlc.narg(machine_id)::bigint IS NULL OR machine_id = sqlc.narg(machine_id))
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateUserLogin :one
UPDATE user_logins
SET
  last_refreshed_at = COALESCE(sqlc.narg(last_refreshed_at), last_refreshed_at),
  error = COALESCE(sqlc.narg(error), error),
  two_factor_authenticated = COALESCE(sqlc.narg(two_factor_authenticated), two_factor_authenticated)
WHERE id = sqlc.arg(id)
RETURNING *;
