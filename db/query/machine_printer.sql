-- name: CreateMachinePrinter :one
INSERT INTO machine_printer (
  machine_id, status, temperature, current, enabled
) VALUES (
  $1, $2, $3, $4, $5
) RETURNING *;

-- name: GetLatestMachinePrinterByMachineId :one
SELECT * FROM machine_printer
WHERE machine_id = $1 AND current = true LIMIT 1;

-- name: UnsetLastMachinePrinterByMachineId :exec
UPDATE machine_printer
SET current = false
WHERE machine_id = $1 AND current = true;

-- name: ListMachinePrintersByMachineId :many
SELECT * FROM machine_printer
WHERE machine_id = sqlc.arg(machine_id)
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
