-- name: CreateTransactionSyncItem :one
INSERT INTO transaction_sync_items (
  transaction_id, sync_id, status
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: CreateManyTransactionSyncItems :copyfrom
INSERT INTO transaction_sync_items (
  transaction_id, sync_id, status
) VALUES (
  $1, $2, $3
);

-- name: GetTransactionSyncItem :one
SELECT * FROM transaction_sync_items
WHERE id = $1 LIMIT 1;

-- name: ListTransactionSyncItems :many
SELECT * FROM transaction_sync_items
WHERE (sqlc.narg(transaction_id)::bigint IS NULL OR transaction_id = sqlc.narg(transaction_id))
  AND (sqlc.narg(sync_id)::bigint IS NULL OR sync_id = sqlc.narg(sync_id))
  AND (sqlc.narg(status)::sync_status_enum IS NULL OR status = sqlc.narg(status))
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateTransactionSyncItem :one
UPDATE transaction_sync_items
SET status = $2,
    error = $3,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: DeleteTransactionSyncItem :exec
DELETE FROM transaction_sync_items
WHERE id = $1;
