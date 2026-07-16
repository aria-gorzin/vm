-- name: CreateTransactionSyncConfig :one
INSERT INTO transaction_sync_configs (
  client_id, machine_id, enabled, url, api_key_secret_encrypted, username_secret_encrypted, password_secret_encrypted
) VALUES (
  $1, $2, $3, $4, $5, $6, $7
) RETURNING *;

-- name: GetTransactionSyncConfig :one
SELECT * FROM transaction_sync_configs
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetTransactionSyncConfigByClientIdAndMachineId :one
SELECT * FROM transaction_sync_configs
WHERE client_id = $1 AND machine_id = $2 AND deleted_at IS NULL LIMIT 1;

-- name: ListTransactionSyncConfigs :many
SELECT * FROM transaction_sync_configs
WHERE deleted_at IS NULL
  AND (sqlc.narg(client_id)::bigint IS NULL OR client_id = sqlc.narg(client_id))
  AND (sqlc.narg(machine_id)::bigint IS NULL OR machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(enabled)::bool IS NULL OR enabled = sqlc.narg(enabled))
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateTransactionSyncConfigPut :one
UPDATE transaction_sync_configs
SET 
    enabled = $2,
    url = $3,
    api_key_secret_encrypted = $4,
    username_secret_encrypted = $5,
    password_secret_encrypted = $6,
    updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteTransactionSyncConfig :one
UPDATE transaction_sync_configs
SET deleted_at = now(),
    updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
