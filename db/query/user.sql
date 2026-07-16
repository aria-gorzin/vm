-- name: CreateUser :one
INSERT INTO users (
  name, email, phone, password_hash, enabled
) VALUES (
  $1, $2, $3, $4, $5
) RETURNING *;

-- name: GetUser :one
SELECT * FROM users
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetUserForUpdate :one
SELECT * FROM users
WHERE id = $1 AND deleted_at IS NULL LIMIT 1
FOR NO KEY UPDATE;

-- name: GetUserByEmail :one
SELECT * FROM users
WHERE lower(email) = lower($1) AND deleted_at IS NULL LIMIT 1;

-- name: ListUsers :many
SELECT * FROM users
WHERE
  deleted_at IS NULL
  AND (sqlc.narg(enabled)::bool IS NULL OR enabled = sqlc.narg(enabled))
  AND (sqlc.narg(email_verified)::bool IS NULL OR email_verified = sqlc.narg(email_verified))
  AND (sqlc.narg(phone_verified)::bool IS NULL OR phone_verified = sqlc.narg(phone_verified))
  AND (sqlc.narg(search)::text IS NULL OR name ILIKE '%' || sqlc.narg(search) || '%' OR email ILIKE '%' || sqlc.narg(search) || '%')
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateUser :one
UPDATE users
SET
  name = $2,
  email = $3,
  email_verified = $4,
  phone = $5,
  phone_verified = $6,
  password_hash = $7,
  two_factor_type = $8,
  totp_secret_encrypted = $9,
  enabled = $10,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteUser :one
UPDATE users
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
