-- name: CreateExternalVoucherUsage :one
INSERT INTO external_voucher_usage (
  voucher_code, transaction_id, redeemed, error
) VALUES (
  $1, $2, $3, $4
) RETURNING *;

-- name: GetExternalVoucherUsageByTransactionId :many
SELECT * FROM external_voucher_usage
WHERE transaction_id = $1;

-- name: GetExternalVoucherUsageForUpdate :one
SELECT * FROM external_voucher_usage
WHERE voucher_code = $1 AND transaction_id = $2
LIMIT 1
FOR NO KEY UPDATE;

-- name: UpdateExternalVoucherUsage :one
UPDATE external_voucher_usage
SET
  redeemed = $2,
  error = $3
WHERE id = $1
RETURNING *;

-- name: ListClientExternalVoucherUsages :many
SELECT evu.*, t.machine_id FROM external_voucher_usage evu
JOIN transactions t ON evu.transaction_id = t.id
JOIN machines m ON t.machine_id = m.id
WHERE
  m.client_id = $1
  AND (sqlc.narg(voucher_code)::varchar IS NULL OR evu.voucher_code = sqlc.narg(voucher_code))
ORDER BY evu.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
