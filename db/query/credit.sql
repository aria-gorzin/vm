-- name: CreateCredit :one
INSERT INTO credits (
  name, original_transaction_id, client_id, is_valid, amount, user_id, code, expiry_date, note, machine_id, cylinder_id, creator_id
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12
) RETURNING *;

-- name: GetCredit :one
SELECT * FROM credits
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetCreditDetails :one
SELECT cr.*, cl.name AS credit_name FROM credits cr
JOIN clients cl ON cr.client_id = cl.id
WHERE cr.id = $1 AND cr.deleted_at IS NULL LIMIT 1;

-- name: GetCreditForUpdate :one
SELECT * FROM credits
WHERE id = $1 AND deleted_at IS NULL LIMIT 1
FOR NO KEY UPDATE;

-- name: GetCreditByClientIdAndCode :one
SELECT * FROM credits
WHERE client_id = $1 AND code = $2 AND deleted_at IS NULL LIMIT 1;

-- name: GetCreditDetailsByClientIdAndCode :one
SELECT cr.*, cl.name AS credit_name FROM credits cr
JOIN clients cl ON cr.client_id = cl.id
WHERE cr.client_id = $1 AND cr.code = $2 AND cr.deleted_at IS NULL LIMIT 1;

-- name: ListCredits :many
SELECT cr.*, cl.name AS credit_name FROM credits cr
JOIN clients cl ON cr.client_id = cl.id
WHERE cr.deleted_at IS NULL
  AND (sqlc.narg(client_id)::bigint IS NULL OR cr.client_id = sqlc.narg(client_id))
  AND (sqlc.narg(user_id)::bigint IS NULL OR cr.user_id = sqlc.narg(user_id))
  AND (sqlc.narg(machine_id)::bigint IS NULL OR cr.machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(cylinder_id)::bigint IS NULL OR cr.cylinder_id = sqlc.narg(cylinder_id))
  AND (sqlc.narg(creator_id)::bigint IS NULL OR cr.creator_id = sqlc.narg(creator_id))
  AND (sqlc.narg(is_valid)::bool IS NULL OR cr.is_valid = sqlc.narg(is_valid))
  AND (sqlc.narg(expired)::bool IS NULL OR (sqlc.narg(expired) = true AND cr.expiry_date < now()) OR (sqlc.narg(expired) = false AND cr.expiry_date >= now()))
  AND (sqlc.narg(name)::text IS NULL OR cr.name ILIKE '%' || sqlc.narg(name) || '%')
ORDER BY cr.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateCredit :one
UPDATE credits
SET
  is_valid = $2,
  amount = $3,
  note = $4,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteCredit :one
UPDATE credits
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
