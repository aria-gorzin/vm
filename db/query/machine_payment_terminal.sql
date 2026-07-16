-- name: CreateMachinePaymentTerminal :one
INSERT INTO machine_payment_terminal (
  machine_id, error, transfering, generating_report, enabled, current
) VALUES (
  $1, $2, $3, $4, $5, $6
) RETURNING *;

-- name: GetLatestMachinePaymentTerminalByMachineId :one
SELECT * FROM machine_payment_terminal
WHERE machine_id = $1 AND current = true LIMIT 1;

-- name: UnsetLastMachinePaymentTerminalByMachineId :exec
UPDATE machine_payment_terminal
SET current = false
WHERE machine_id = $1 AND current = true;

-- name: ListMachinePaymentTerminalsByMachineId :many
SELECT * FROM machine_payment_terminal
WHERE machine_id = sqlc.arg(machine_id)
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
