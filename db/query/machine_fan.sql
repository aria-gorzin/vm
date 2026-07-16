-- name: CreateMachineFan :one
INSERT INTO machine_fan (
  machine_id, "on", temperature, current, enabled
) VALUES (
  $1, $2, $3, $4, $5
) RETURNING *;

-- name: GetLatestMachineFanByMachineId :one
SELECT * FROM machine_fan
WHERE machine_id = $1 AND current = true LIMIT 1;

-- name: UnsetLastMachineFanByMachineId :exec
UPDATE machine_fan
SET current = false
WHERE machine_id = $1 AND current = true;

-- name: ListMachineFansByMachineId :many
SELECT * FROM machine_fan
WHERE machine_id = sqlc.arg(machine_id)
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
