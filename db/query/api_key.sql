-- name: CreateApiKey :one
INSERT INTO api_keys (
  key_prefix, key_hash, client_id, user_group_id, read_only
) VALUES (
  $1, $2, $3, $4, $5
) RETURNING *;

-- name: GetApiKey :one
SELECT * FROM api_keys
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetApiKeyByPrefix :one
SELECT * FROM api_keys
WHERE key_prefix = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetApiKeyByHash :one
SELECT * FROM api_keys
WHERE key_hash = $1 AND deleted_at IS NULL LIMIT 1;

-- name: ListApiKeys :many
SELECT * FROM api_keys
WHERE (sqlc.narg(client_id)::bigint IS NULL OR client_id = sqlc.narg(client_id))
  AND (sqlc.narg(user_group_id)::bigint IS NULL OR user_group_id = sqlc.narg(user_group_id))
  AND (sqlc.narg(read_only)::bool IS NULL OR read_only = sqlc.narg(read_only))
  AND (sqlc.narg(active_only)::bool IS NOT TRUE OR deleted_at IS NULL)
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateApiKey :one
UPDATE api_keys
SET last_used_at = $2,
    read_only = $3,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: SoftDeleteApiKey :one
UPDATE api_keys SET deleted_at = now() 
WHERE id = $1 AND deleted_at IS NULL RETURNING *;
