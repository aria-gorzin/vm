-- name: CreateTransactionNote :one
INSERT INTO transaction_notes (
  transaction_id, user_id, note
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetTransactionNote :one
SELECT * FROM transaction_notes
WHERE id = $1 LIMIT 1;

-- name: ListTransactionNotes :many
SELECT * FROM transaction_notes
WHERE transaction_id = $1
ORDER BY created_at DESC;

-- name: UpdateTransactionNote :one
UPDATE transaction_notes
SET
  note = $2,
  updated_at = now()
WHERE
  id = $1
RETURNING *;

-- name: SoftDeleteTransactionNote :one
UPDATE transaction_notes
SET
  deleted_at = now()
WHERE
  id = $1
RETURNING *;
