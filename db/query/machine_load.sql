-- name: CreateMachineLoad :one
INSERT INTO machine_loads (
  machine_id, user_id, load_request_id
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetMachineLoadDetails :one
SELECT ml.*, m.name AS machine_name, u.name AS user_name
FROM machine_loads ml
JOIN machines m ON ml.machine_id = m.id
JOIN users u ON ml.user_id = u.id
WHERE ml.id = $1;

-- name: GetMachineLoad :one
SELECT * FROM machine_loads
WHERE id = $1 LIMIT 1;

-- name: GetMachineLoadForUpdate :one
SELECT * FROM machine_loads
WHERE id = $1 LIMIT 1
FOR NO KEY UPDATE;

-- name: GetRunningMachineLoadByMachineId :one
SELECT * FROM machine_loads
WHERE completed_at IS NULL AND machine_id = $1
ORDER BY created_at DESC LIMIT 1;

-- name: ListMachineLoads :many
SELECT ml.*, m.name AS machine_name, u.name AS user_name
FROM machine_loads ml
JOIN machines m ON ml.machine_id = m.id
JOIN users u ON ml.user_id = u.id
WHERE
  (sqlc.narg(machine_id)::bigint IS NULL OR ml.machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(user_id)::bigint IS NULL OR ml.user_id = sqlc.narg(user_id))
  AND (sqlc.narg(load_request_id)::bigint IS NULL OR ml.load_request_id = sqlc.narg(load_request_id))
  AND (
    sqlc.narg(completed)::bool IS NULL
    OR (sqlc.narg(completed) = true AND ml.completed_at IS NOT NULL)
    OR (sqlc.narg(completed) = false AND ml.completed_at IS NULL)
  )
ORDER BY ml.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: CompleteMachineLoad :one
UPDATE machine_loads
SET
  completed_at = now()
WHERE
  id = $1
RETURNING *;
