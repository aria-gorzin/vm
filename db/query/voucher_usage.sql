-- name: CreateVoucherUsage :one
INSERT INTO voucher_usage (
  voucher_id, user_id, transaction_id, redeemed
) VALUES (
  $1, $2, $3, $4
) RETURNING *;

-- name: GetVoucherUsage :one
SELECT * FROM voucher_usage
WHERE id = $1 LIMIT 1;

-- name: GetVoucherUsageByVoucherIdAndUserIdAndTransactionId :one
SELECT * FROM voucher_usage
WHERE voucher_id = $1 AND user_id = $2 AND transaction_id = $3 LIMIT 1;

-- name: ListVoucherUsages :many
SELECT * FROM voucher_usage
WHERE (sqlc.narg(voucher_id)::bigint IS NULL OR voucher_id = sqlc.narg(voucher_id))
  AND (sqlc.narg(user_id)::bigint IS NULL OR user_id = sqlc.narg(user_id))
  AND (sqlc.narg(transaction_id)::bigint IS NULL OR transaction_id = sqlc.narg(transaction_id))
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateVoucherUsage :one
UPDATE voucher_usage
SET redeemed = $2
WHERE id = $1
RETURNING *;
