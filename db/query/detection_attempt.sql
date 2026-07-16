-- name: CreateDetectionAttempt :one
INSERT INTO detection_attempts (
  transaction_id, cylinder_id, image, detected_identifier, confidence, error
) VALUES (
  $1, $2, $3, $4, $5, $6
) RETURNING *;

-- name: GetTransactionDetectionAttempts :many
SELECT * FROM detection_attempts
WHERE transaction_id = $1;

-- name: ListDetectionAttempts :many
SELECT * FROM detection_attempts
WHERE (sqlc.narg(transaction_id)::bigint IS NULL OR transaction_id = sqlc.narg(transaction_id))
  AND (sqlc.narg(cylinder_id)::bigint IS NULL OR cylinder_id = sqlc.narg(cylinder_id))
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
