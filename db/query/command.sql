-- name: CreateCommand :one
INSERT INTO commands (
  machine_id, transaction_id, user_id, command, data
) VALUES (
  $1, $2, $3, $4, $5
) RETURNING *;

-- name: GetCommand :one
SELECT * FROM commands
WHERE id = $1 LIMIT 1;

-- name: GetCommandDetails :one
SELECT c.*, m.name AS machine_name, u.name AS user_name
FROM commands c
LEFT JOIN machines m ON c.machine_id = m.id
LEFT JOIN users u ON c.user_id = u.id
WHERE c.id = $1 LIMIT 1;

-- name: GetCommandForUpdate :one
SELECT * FROM commands
WHERE id = $1 LIMIT 1
FOR NO KEY UPDATE;

-- name: ListCommands :many
SELECT c.*, m.name AS machine_name, u.name AS user_name FROM commands c
LEFT JOIN machines m ON c.machine_id = m.id
LEFT JOIN users u ON c.user_id = u.id
WHERE (sqlc.narg(machine_id)::bigint IS NULL OR c.machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(transaction_id)::bigint IS NULL OR c.transaction_id = sqlc.narg(transaction_id))
  AND (sqlc.narg(user_id)::bigint IS NULL OR c.user_id = sqlc.narg(user_id))
ORDER BY c.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateCommand :one
UPDATE commands
SET response = coalesce(sqlc.narg(response), response),
  sent_at = coalesce(sqlc.narg(sent_at), sent_at),
  responded_at = coalesce(sqlc.narg(responded_at), responded_at)
WHERE id = sqlc.arg(id)
RETURNING *;

-- name: DeleteCommand :exec
DELETE FROM commands
WHERE id = $1;
