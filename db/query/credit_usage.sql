-- name: CreateCreditUsage :one
INSERT INTO credit_usage (
  credit_id, transaction_id, redeemed, amount
) VALUES (
  $1, $2, $3, $4
) RETURNING *;

-- name: GetCreditUsage :one
SELECT * FROM credit_usage
WHERE id = $1 LIMIT 1;

-- name: GetCreditUsageForUpdate :one
SELECT * FROM credit_usage
WHERE id = $1 LIMIT 1
FOR NO KEY UPDATE;

-- name: GetCreditUsageByCreditIdAndTransactionId :one
SELECT * FROM credit_usage
WHERE credit_id = $1 AND transaction_id = $2 LIMIT 1;

-- name: ListCreditUsageByTransactionId :many
SELECT cu.*, cr.name AS credit_name, cr.code AS credit_code FROM credit_usage cu
JOIN credits cr ON cu.credit_id = cr.id
WHERE cu.transaction_id = $1
ORDER BY cu.created_at DESC;

-- name: ListCreditUsageByCreditId :many
SELECT cu.*, cr.name AS credit_name, cr.code AS credit_code FROM credit_usage cu
JOIN credits cr ON cu.credit_id = cr.id
WHERE cu.credit_id = $1
ORDER BY cu.created_at DESC;

-- name: UpdateCreditUsage :one
UPDATE credit_usage
SET redeemed = $2
WHERE id = $1
RETURNING *;
