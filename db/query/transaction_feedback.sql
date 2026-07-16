-- name: CreateTransactionFeedback :one
INSERT INTO transaction_feedbacks (
  transaction_id, user_id, score, comment
) VALUES (
  $1, $2, $3, $4
) RETURNING *;

-- name: GetTransactionFeedback :one
SELECT * FROM transaction_feedbacks
WHERE transaction_id = $1 LIMIT 1;

-- name: ListTransactionFeedback :many
SELECT * FROM transaction_feedbacks
WHERE
  (sqlc.narg(user_id)::bigint IS NULL OR user_id = sqlc.narg(user_id))
  AND (sqlc.narg(score)::int IS NULL OR score = sqlc.narg(score))
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
