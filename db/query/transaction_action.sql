-- name: CreateTransactionAction :one
INSERT INTO transaction_actions (
  transaction_id, action, status, error, metadata
) VALUES (
  $1, $2, $3, $4, $5
) RETURNING *;

-- name: GetTransactionAction :one
SELECT * FROM transaction_actions
WHERE id = $1 LIMIT 1;

-- name: ListTransactionActions :many
SELECT * FROM transaction_actions
WHERE transaction_id = $1
ORDER BY created_at;

-- name: UpdateTransactionAction :one
UPDATE transaction_actions
SET
  status = $2,
  error = $3,
  metadata = $4,
  updated_at = now()
WHERE id = $1
RETURNING *;
