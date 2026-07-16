-- name: CreatePricingScheduleItem :one
INSERT INTO pricing_schedule_items (
  schedule_id, start_at, end_at
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetPricingScheduleItem :one
SELECT * FROM pricing_schedule_items
WHERE id = $1 LIMIT 1;

-- name: ListPricingScheduleItems :many
SELECT * FROM pricing_schedule_items
WHERE (sqlc.narg(schedule_id)::bigint IS NULL OR schedule_id = sqlc.narg(schedule_id))
  AND (sqlc.narg('from')::timestamptz IS NULL OR end_at > sqlc.narg('from'))
  AND (sqlc.narg('to')::timestamptz IS NULL OR start_at < sqlc.narg('to'))
ORDER BY start_at
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdatePricingScheduleItem :one
UPDATE pricing_schedule_items
SET
  start_at = $2,
  end_at = $3,
  updated_at = now()
WHERE id = $1
RETURNING *;

-- name: DeletePricingScheduleItem :exec
DELETE FROM pricing_schedule_items
WHERE id = $1;
