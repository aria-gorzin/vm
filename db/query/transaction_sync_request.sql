-- name: CreateTransactionSyncRequest :one
INSERT INTO transaction_sync_requests (
  user_id, request_type, name, status, error
) VALUES (
  $1, $2, $3, $4, $5
) RETURNING *;

-- name: GetTransactionSyncRequest :one
SELECT * FROM transaction_sync_requests
WHERE id = $1 LIMIT 1;

-- name: GetTransactionSyncRequestForUpdate :one
SELECT * FROM transaction_sync_requests
WHERE id = $1 LIMIT 1
FOR NO KEY UPDATE;

-- name: ListTransactionSyncRequests :many
SELECT * FROM transaction_sync_requests
WHERE (sqlc.narg(user_id)::bigint IS NULL OR user_id = sqlc.narg(user_id))
  AND (sqlc.narg(status)::sync_status_enum IS NULL OR status = sqlc.narg(status))
  AND (sqlc.narg(request_type)::sync_request_type_enum IS NULL OR request_type = sqlc.narg(request_type))
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateTransactionSyncRequest :one
UPDATE transaction_sync_requests
SET status = $2,
    error = $3,
    updated_at = now()
WHERE id = $1
RETURNING *;
