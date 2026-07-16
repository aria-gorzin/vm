-- name: CreatePricingSchedule :one
INSERT INTO pricing_schedules (
  client_id, name
) VALUES (
  $1, $2
) RETURNING *;

-- name: GetPricingSchedule :one
SELECT * FROM pricing_schedules
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: ListPricingSchedules :many
SELECT * FROM pricing_schedules
WHERE deleted_at IS NULL
  AND (sqlc.narg(client_id)::bigint IS NULL OR client_id = sqlc.narg(client_id))
  AND (sqlc.narg(search)::text IS NULL OR name ILIKE '%' || sqlc.narg(search) || '%')
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdatePricingSchedulePut :one
UPDATE pricing_schedules
SET client_id = $2,
  name = $3,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: UpdatePricingSchedulePatch :one
UPDATE pricing_schedules
SET client_id = coalesce(sqlc.narg(client_id), client_id),
  name = coalesce(sqlc.narg(name), name),
  updated_at = now()
WHERE id = sqlc.arg(id) AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeletePricingSchedule :one
UPDATE pricing_schedules
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
