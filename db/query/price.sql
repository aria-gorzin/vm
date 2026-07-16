-- name: CreatePrice :one
INSERT INTO prices (
  name, in_cylinder_id, out_cylinder_id, machine_group_id, schedule_id, amount, enabled
) VALUES (
  $1, $2, $3, $4, $5, $6, $7
) RETURNING *;

-- name: GetPrice :one
SELECT * FROM prices
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetPriceForUpdate :one
SELECT * FROM prices
WHERE id = $1 AND deleted_at IS NULL LIMIT 1
FOR NO KEY UPDATE;

-- name: GetPriceByInCylinderIdAndOutCylinderIdAndMachineGroupIdAndScheduleId :one
SELECT * FROM prices
WHERE in_cylinder_id = $1 AND out_cylinder_id = $2 AND machine_group_id = $3 AND schedule_id = $4 AND deleted_at IS NULL LIMIT 1;

-- name: ListPrices :many
SELECT
  p.*,
  c1.name AS in_cylinder_name,
  c2.name AS out_cylinder_name,
  c1.image AS in_cylinder_image,
  c2.image AS out_cylinder_image
FROM prices p
LEFT JOIN cylinders c1 ON p.in_cylinder_id = c1.id
JOIN cylinders c2 ON p.out_cylinder_id = c2.id
WHERE p.deleted_at IS NULL
  AND (sqlc.narg(in_cylinder_id)::bigint IS NULL OR p.in_cylinder_id = sqlc.narg(in_cylinder_id))
  AND (sqlc.narg(out_cylinder_id)::bigint IS NULL OR p.out_cylinder_id = sqlc.narg(out_cylinder_id))
  AND (sqlc.narg(machine_group_id)::bigint IS NULL OR p.machine_group_id = sqlc.narg(machine_group_id))
  AND (sqlc.narg(schedule_id)::bigint IS NULL OR p.schedule_id = sqlc.narg(schedule_id))
  AND (sqlc.narg(enabled)::bool IS NULL OR p.enabled = sqlc.narg(enabled))
ORDER BY p.id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdatePrice :one
UPDATE prices
SET
  name = $2,
  amount = $3,
  enabled = $4,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeletePrice :one
UPDATE prices
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
