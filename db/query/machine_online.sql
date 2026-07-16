-- name: CreateMachineOnline :one
INSERT INTO machine_onlines (
  machine_id, online, current
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetLatestMachineOnlineByMachineId :one
SELECT * FROM machine_onlines
WHERE machine_id = $1 AND current = true
LIMIT 1;

-- name: UnsetLastMachineOnlineByMachineId :exec
UPDATE machine_onlines
SET current = false
WHERE machine_id = $1 AND current = true;

-- name: ListMachineOnlinesByMachineId :many
SELECT * FROM machine_onlines
WHERE machine_id = sqlc.arg(machine_id)
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
