-- name: CreatePart :one
INSERT INTO parts (
  name, description
) VALUES (
  $1, $2
) RETURNING *;

-- name: GetPart :one
SELECT * FROM parts
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetPartByName :one
SELECT * FROM parts
WHERE name = $1 AND deleted_at IS NULL LIMIT 1;

-- name: ListParts :many
SELECT * FROM parts
WHERE deleted_at IS NULL
  AND (sqlc.narg(search)::text IS NULL OR name ILIKE '%' || sqlc.narg(search) || '%')
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdatePart :one
UPDATE parts
SET name = $2,
    description = $3,
    updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeletePart :one
UPDATE parts
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
