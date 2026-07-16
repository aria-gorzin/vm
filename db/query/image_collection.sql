-- name: CreateImageCollection :one
INSERT INTO image_collections (
  user_id, machine_id, status, error, name
) VALUES (
  $1, $2, $3, $4, $5
) RETURNING *;

-- name: GetImageCollection :one
SELECT * FROM image_collections
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetImageCollectionForUpdate :one
SELECT * FROM image_collections
WHERE id = $1 AND deleted_at IS NULL LIMIT 1
FOR NO KEY UPDATE;

-- name: GetImageCollectionDetails :one
SELECT 
  ic.*,
  u.name AS user_name,
  m.name AS machine_name
FROM image_collections ic
JOIN users u ON ic.user_id = u.id
JOIN machines m ON ic.machine_id = m.id
WHERE ic.id = $1 AND ic.deleted_at IS NULL LIMIT 1;

-- name: ListImageCollections :many
SELECT 
  ic.*,
  u.name AS user_name,
  m.name AS machine_name
FROM image_collections ic
JOIN users u ON ic.user_id = u.id
JOIN machines m ON ic.machine_id = m.id
WHERE ic.deleted_at IS NULL
  AND (sqlc.narg(user_id)::bigint IS NULL OR ic.user_id = sqlc.narg(user_id))
  AND (sqlc.narg(machine_id)::bigint IS NULL OR ic.machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(status)::collection_status_enum IS NULL OR ic.status = sqlc.narg(status))
ORDER BY ic.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateImageCollection :one
UPDATE image_collections
SET 
    status = $2,
    error = $3,
    updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteImageCollection :one
UPDATE image_collections
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
