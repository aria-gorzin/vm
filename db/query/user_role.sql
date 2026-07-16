-- name: CreateUserRole :one
INSERT INTO user_roles (
  user_id, client_id, group_id, role, read_only, default_pin, enabled
) VALUES (
  $1, $2, $3, $4, $5, $6, $7
) RETURNING *;

-- name: GetUserRole :one
SELECT * FROM user_roles
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetUserRoleByUserIdAndClientIdAndGroupIdAndRole :one
SELECT * FROM user_roles
WHERE user_id = $1 AND client_id = $2 AND group_id = $3 AND role = $4 AND deleted_at IS NULL LIMIT 1;

-- name: ListUserRoles :many
SELECT * FROM user_roles
WHERE
  deleted_at IS NULL
  AND (sqlc.narg(user_id)::bigint IS NULL OR user_id = sqlc.narg(user_id))
  AND (sqlc.narg(client_id)::bigint IS NULL OR client_id = sqlc.narg(client_id))
  AND (sqlc.narg(group_id)::bigint IS NULL OR group_id = sqlc.narg(group_id))
  AND (sqlc.narg(role)::user_role_enum IS NULL OR role = sqlc.narg(role))
  AND (sqlc.narg(enabled)::bool IS NULL OR enabled = sqlc.narg(enabled))
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateUserRole :one
UPDATE user_roles
SET
  group_id = $2,
  role = $3,
  read_only = $4,
  default_pin = $5,
  enabled = $6,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteUserRole :one
UPDATE user_roles
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
