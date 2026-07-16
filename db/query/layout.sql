-- name: CreateLayout :one
INSERT INTO layouts (
  name
) VALUES (
  $1
) RETURNING *;

-- name: GetLayout :one
SELECT * FROM layouts
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: ListLayouts :many
SELECT * FROM layouts
WHERE deleted_at IS NULL
ORDER BY id;

-- name: UpdateLayout :one
UPDATE layouts
SET name = $2
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteLayout :one
UPDATE layouts
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
