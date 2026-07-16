-- name: CreateRefund :one
INSERT INTO refunds (
  payment_id, amount, refunded_by_id
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetRefund :one
SELECT * FROM refunds
WHERE id = $1 LIMIT 1;

-- name: GetRefundForUpdate :one
SELECT * FROM refunds
WHERE id = $1 LIMIT 1
FOR NO KEY UPDATE;

-- name: ListRefunds :many
SELECT * FROM refunds
WHERE payment_id = $1
ORDER BY created_at DESC;

-- name: UpdateRefundPatch :one
UPDATE refunds
SET
  status = COALESCE(sqlc.narg(status), status),
  error = COALESCE(sqlc.narg(error), error),
  receipt = COALESCE(sqlc.narg(receipt), receipt),
  receipt_url = COALESCE(sqlc.narg(receipt_url), receipt_url),
  updated_at = now()
WHERE id = sqlc.arg(id)
RETURNING *;
