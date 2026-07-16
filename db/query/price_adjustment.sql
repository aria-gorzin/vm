-- name: CreatePriceAdjustment :one
INSERT INTO price_adjustments (
  transaction_id, type, amount
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetPriceAdjustment :one
SELECT * FROM price_adjustments
WHERE id = $1 LIMIT 1;

-- name: ListPriceAdjustments :many
SELECT * FROM price_adjustments
WHERE
  (sqlc.narg(transaction_id)::bigint IS NULL OR transaction_id = sqlc.narg(transaction_id))
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
