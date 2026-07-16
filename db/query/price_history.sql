-- name: CreatePriceHistory :one
INSERT INTO price_history (
  price_id, amount, enabled, user_id
) VALUES (
  $1, $2, $3, $4
) RETURNING *;

-- name: GetPriceHistory :one
SELECT * FROM price_history
WHERE id = $1 LIMIT 1;

-- name: GetLatestPriceHistoryByPriceId :one
SELECT * FROM price_history
WHERE price_id = $1 ORDER BY created_at DESC LIMIT 1;

-- name: ListPriceHistories :many
SELECT ph.*,
  p.name AS price_name,
  p.in_cylinder_id,
  p.out_cylinder_id,
  c1.name AS in_cylinder_name,
  c2.name AS out_cylinder_name,
  c1.image AS in_cylinder_image,
  c2.image AS out_cylinder_image
FROM price_history ph
JOIN prices p ON ph.price_id = p.id
LEFT JOIN cylinders c1 ON p.in_cylinder_id = c1.id
JOIN cylinders c2 ON p.out_cylinder_id = c2.id
WHERE p.deleted_at IS NULL
  AND (sqlc.narg(enabled)::bool IS NULL OR ph.enabled = sqlc.narg(enabled))
  AND (sqlc.narg(price_id)::bigint IS NULL OR ph.price_id = sqlc.narg(price_id))
  AND (sqlc.narg(user_id)::bigint IS NULL OR ph.user_id = sqlc.narg(user_id))
ORDER BY ph.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
