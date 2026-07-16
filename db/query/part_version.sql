-- name: CreatePartVersion :one
INSERT INTO part_versions (
  part_id, version, description
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetPartVersion :one
SELECT * FROM part_versions
WHERE id = $1 LIMIT 1;

-- name: GetPartVersionByPartIdAndVersion :one
SELECT * FROM part_versions
WHERE part_id = $1 AND version = $2 LIMIT 1;

-- name: ListPartVersions :many
SELECT
  pv.*,
  p.name AS part_name
FROM part_versions pv
JOIN parts p ON pv.part_id = p.id
WHERE p.deleted_at IS NULL
  AND (sqlc.narg(search)::text IS NULL OR pv.version ILIKE '%' || sqlc.narg(search) || '%')
  AND (sqlc.narg(part_name)::text IS NULL OR p.name ILIKE '%' || sqlc.narg(part_name) || '%')
  AND (sqlc.narg(part_id)::bigint IS NULL OR pv.part_id = sqlc.narg(part_id))
ORDER BY pv.id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdatePartVersion :one
UPDATE part_versions
SET 
    version = $2,
    description = $3,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: DeletePartVersion :exec
DELETE FROM part_versions
WHERE id = $1;
