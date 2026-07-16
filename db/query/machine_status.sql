-- name: CreateMachineStatus :one
INSERT INTO machine_status (
  machine_id, status, error
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetMachineStatusByMachineId :one
SELECT * FROM machine_status
WHERE machine_id = $1 LIMIT 1;

-- name: GetMachineStatusByMachineIdForUpdate :one
SELECT * FROM machine_status
WHERE machine_id = $1 LIMIT 1
FOR NO KEY UPDATE;

-- name: ListMachineStatuses :many
SELECT * FROM machine_status
WHERE machine_id = sqlc.arg(machine_id)
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateMachineStatus :one
UPDATE machine_status
SET
  status = $2,
  error = $3,
  updated_at = now()
WHERE id = $1
RETURNING *;
