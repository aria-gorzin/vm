-- name: CreateMachineError :one
INSERT INTO machine_errors (
  machine_id, machine_part_id, ui_page, ui_snapshot, is_blocker, duration, error, note
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8
) RETURNING *;

-- name: GetMachineOpenErrors :many
SELECT * FROM machine_errors
WHERE machine_id = $1 AND finished_at IS NULL;

-- name: ListMachineErrorsByMachineId :many
SELECT * FROM machine_errors
WHERE machine_id = sqlc.arg(machine_id)
  AND (sqlc.narg(machine_part_id)::bigint IS NULL OR machine_part_id = sqlc.narg(machine_part_id))
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateMachineErrorFinished :one
UPDATE machine_errors
SET finished_at = now()
WHERE id = sqlc.arg(id)
RETURNING *;

-- name: UpdateMachineErrorNote :one
UPDATE machine_errors
SET note = sqlc.arg(note)
WHERE id = sqlc.arg(id)
RETURNING *;
