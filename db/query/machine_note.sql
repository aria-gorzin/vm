-- name: CreateMachineNote :one
INSERT INTO machine_notes (
  machine_id, needs_attention, user_id, note, is_public
) VALUES (
  $1, $2, $3, $4, $5
) RETURNING *;

-- name: GetMachineNote :one
SELECT * FROM machine_notes
WHERE id = $1 AND removed_at IS NULL
LIMIT 1;

-- name: ListMachineNotes :many
SELECT mn.*, m.name AS machine_name, u.name AS user_name
FROM machine_notes mn
JOIN machines m ON mn.machine_id = m.id
JOIN users u ON mn.user_id = u.id
WHERE
  mn.removed_at IS NULL
  AND (mn.is_public = true OR mn.user_id = sqlc.narg(user_id))
  AND (sqlc.narg(machine_id)::bigint IS NULL OR mn.machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(user_id)::bigint IS NULL OR mn.user_id = sqlc.narg(user_id))
  AND (sqlc.narg(needs_attention)::bool IS NULL OR mn.needs_attention = sqlc.narg(needs_attention))
ORDER BY mn.id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateMachineNote :one
UPDATE machine_notes
SET
  note = $2,
  needs_attention = $3,
  is_public = $4
WHERE id = $1 AND removed_at IS NULL
RETURNING *;

-- name: SoftDeleteMachineNote :one
UPDATE machine_notes
SET removed_at = now()
WHERE id = $1 AND removed_at IS NULL
RETURNING *;
