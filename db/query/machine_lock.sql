-- name: CreateMachineLock :one
INSERT INTO machine_locks (
  machine_id, user_id, locked, message, reason, duration, current
) VALUES (
  $1, $2, $3, $4, $5, $6, $7
)
RETURNING *;

-- name: GetMachineLock :one
SELECT * FROM machine_locks
WHERE id = $1 LIMIT 1;

-- name: GetMachineLockByMachineId :one
SELECT * FROM machine_locks
WHERE machine_id = $1 LIMIT 1;

-- name: ListMachineLocks :many
SELECT ml.*, m.name AS machine_name, u.name AS user_name
FROM machine_locks ml
JOIN machines m ON ml.machine_id = m.id
JOIN users u ON ml.user_id = u.id
WHERE (sqlc.narg(machine_id)::bigint IS NULL OR ml.machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(user_id)::bigint IS NULL OR ml.user_id = sqlc.narg(user_id))
  AND (sqlc.narg(locked)::bool IS NULL OR ml.locked = sqlc.narg(locked))
ORDER BY ml.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: DeleteMachineLockByMachineId :exec
DELETE FROM machine_locks
WHERE machine_id = $1;
