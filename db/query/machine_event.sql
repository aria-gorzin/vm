-- name: CreateMachineEvent :one
INSERT INTO machine_events (
  machine_id, load_id, transaction_id, user_id, type, action, error, metadata
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8
) RETURNING *;

-- name: GetMachineEvent :one
SELECT * FROM machine_events
WHERE id = $1 LIMIT 1;

-- name: ListMachineEvents :many
SELECT * FROM machine_events
WHERE
  (sqlc.narg(machine_id)::bigint IS NULL OR machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(load_id)::bigint IS NULL OR load_id = sqlc.narg(load_id))
  AND (sqlc.narg(transaction_id)::bigint IS NULL OR transaction_id = sqlc.narg(transaction_id))
  AND (sqlc.narg(user_id)::bigint IS NULL OR user_id = sqlc.narg(user_id))
  AND (sqlc.narg(type)::machine_event_type_enum IS NULL OR type = sqlc.narg(type))
  AND (sqlc.narg(action)::varchar IS NULL OR action = sqlc.narg(action))
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
