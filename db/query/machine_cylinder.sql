-- name: CreateMachineCylinder :one
INSERT INTO machine_cylinders (
  cylinder_id,
  machine_group_id,
  min,
  target,
  sort_order,
  detection_str,
  missing_cap_penalty,
  missing_valve_penalty,
  missing_label_penalty
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8, $9
) RETURNING *;

-- name: GetMachineCylinder :one
SELECT * FROM machine_cylinders
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetMachineCylindersByMachineGroupId :many
SELECT * FROM machine_cylinders
WHERE machine_group_id = $1 AND deleted_at IS NULL
ORDER BY sort_order ASC;

-- name: GetMachineCylinderForUpdate :one
SELECT * FROM machine_cylinders
WHERE id = $1 AND deleted_at IS NULL LIMIT 1
FOR NO KEY UPDATE;

-- name: ListMachineCylinders :many
SELECT * FROM machine_cylinders
WHERE deleted_at IS NULL
  AND (sqlc.narg(machine_group_id)::bigint IS NULL OR machine_group_id = sqlc.narg(machine_group_id))
  AND (sqlc.narg(cylinder_id)::bigint IS NULL OR cylinder_id = sqlc.narg(cylinder_id))
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateMachineCylinder :one
UPDATE machine_cylinders
SET
  min = $2,
  target = $3,
  sort_order = $4,
  detection_str = $5,
  missing_cap_penalty = $6,
  missing_valve_penalty = $7,
  missing_label_penalty = $8,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteMachineCylinder :one
UPDATE machine_cylinders
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
