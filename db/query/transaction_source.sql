-- name: CreateTransactionSource :one
INSERT INTO transaction_sources (
  transaction_id, source, user_id, creator_id
) VALUES (
  $1, $2, $3, $4
) RETURNING *;

-- name: GetTransactionSource :one
SELECT * FROM transaction_sources
WHERE transaction_id = $1 LIMIT 1;
