-- name: CreateMachineDoor :one
INSERT INTO machine_door (
  machine_id, door, status, current
) VALUES (
  $1, $2, $3, true
) RETURNING *;

-- name: GetLatestMachineDoorByMachineId :many
SELECT * FROM machine_door
WHERE machine_id = $1 AND current = true;

-- name: UnsetLastMachineDoorByMachineId :exec
UPDATE machine_door
SET current = false
WHERE machine_id = $1 AND door = $2 AND current = true;

-- name: ListMachineDoorsByMachineId :many
SELECT * FROM machine_door
WHERE machine_id = sqlc.arg(machine_id)
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
