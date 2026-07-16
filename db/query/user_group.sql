-- name: CreateUserGroup :one
INSERT INTO user_groups (
  name, client_id
) VALUES (
  $1, $2
) RETURNING *;

-- name: GetUserGroup :one
SELECT * FROM user_groups
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: ListUserGroups :many
SELECT * FROM user_groups
WHERE
  deleted_at IS NULL
  AND (sqlc.narg(client_id)::bigint IS NULL OR client_id = sqlc.narg(client_id))
  AND (sqlc.narg(search)::text IS NULL OR name ILIKE '%' || sqlc.narg(search) || '%')
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateUserGroup :one
UPDATE user_groups
SET
  name = $2,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteUserGroup :one
UPDATE user_groups
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
