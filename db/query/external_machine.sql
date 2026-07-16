-- name: CreateExternalMachine :one
INSERT INTO external_machines (
  machine_id,
  external_id,
  name,
  terminal_id,
  store_number,
  metadata
) VALUES (
  $1, $2, $3, $4, $5, $6
) RETURNING *;

-- name: GetExternalMachineByMachineId :one
SELECT * FROM external_machines
WHERE machine_id = $1 LIMIT 1;

-- name: GetExternalMachineByMachineIdForUpdate :one
SELECT * FROM external_machines
WHERE machine_id = $1
FOR NO KEY UPDATE;

-- name: UpdateExternalMachine :one
UPDATE external_machines
SET
  external_id = $2,
  name = $3,
  terminal_id = $4,
  store_number = $5,
  metadata = $6,
  updated_at = now()
WHERE machine_id = $1
RETURNING *;

-- name: DeleteExternalMachine :exec
DELETE FROM external_machines
WHERE machine_id = $1;
