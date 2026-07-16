-- name: CreateMachineGasSensor :one
INSERT INTO machine_gas_sensor (
  machine_id, leak, current
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetLatestMachineGasSensorByMachineId :one
SELECT * FROM machine_gas_sensor
WHERE machine_id = $1 AND current = true LIMIT 1;

-- name: UnsetLastMachineGasSensorByMachineId :exec
UPDATE machine_gas_sensor
SET current = false
WHERE machine_id = $1 AND current = true;

-- name: ListMachineGasSensorsByMachineId :many
SELECT * FROM machine_gas_sensor
WHERE machine_id = sqlc.arg(machine_id)
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
