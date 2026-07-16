-- name: CreateClient :one
INSERT INTO clients (
  vr_name,
  name,
  display_name,
  enabled
) VALUES (
  $1, $2, $3, $4
) RETURNING *;

-- name: GetClient :one
SELECT * FROM clients
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetClientForUpdate :one
SELECT * FROM clients
WHERE id = $1 AND deleted_at IS NULL LIMIT 1
FOR NO KEY UPDATE;

-- name: ListClients :many
SELECT * FROM clients
WHERE
  deleted_at IS NULL
  AND (sqlc.narg(enabled)::bool IS NULL OR enabled = sqlc.narg(enabled))
  AND (
    sqlc.narg(search)::text IS NULL 
    OR vr_name ILIKE '%' || sqlc.narg(search) || '%'
    OR name ILIKE '%' || sqlc.narg(search) || '%'
    OR display_name ILIKE '%' || sqlc.narg(search) || '%'
  )
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateClient :one
UPDATE clients
SET
  vr_name = $2,
  name = $3,
  display_name = $4,
  enabled = $5,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteClient :one
UPDATE clients
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
