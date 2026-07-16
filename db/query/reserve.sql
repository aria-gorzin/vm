-- name: CreateReserve :one
INSERT INTO reserves (
  user_id, transaction_id, in_cylinder_id, out_cylinder_id, machine_id, chamber_id, expires_at
) VALUES (
  $1, $2, $3, $4, $5, $6, $7
) RETURNING *;

-- name: GetReserve :one
SELECT * FROM reserves
WHERE id = $1 LIMIT 1;

-- name: GetReserveForUpdate :one
SELECT * FROM reserves
WHERE id = $1 LIMIT 1
FOR NO KEY UPDATE;

-- name: ListReserves :many
SELECT * FROM reserves
WHERE
  (sqlc.narg(machine_id)::bigint IS NULL OR machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(out_cylinder_id)::bigint IS NULL OR out_cylinder_id = sqlc.narg(out_cylinder_id))
  AND (sqlc.narg(in_cylinder_id)::bigint IS NULL OR in_cylinder_id = sqlc.narg(in_cylinder_id))
  AND (sqlc.narg(user_id)::bigint IS NULL OR user_id = sqlc.narg(user_id))
  AND (sqlc.narg(transaction_id)::bigint IS NULL OR transaction_id = sqlc.narg(transaction_id))
  AND (sqlc.narg(chamber_id)::bigint IS NULL OR chamber_id = sqlc.narg(chamber_id))
  AND (sqlc.narg(active_only)::bool IS NOT TRUE OR (used_at IS NULL AND canceled_at IS NULL AND (expires_at IS NULL OR expires_at > now())))
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateReserve :one
UPDATE reserves
SET
  used_at = COALESCE(sqlc.narg(used_at), used_at),
  canceled_at = COALESCE(sqlc.narg(canceled_at), canceled_at),
  updated_at = now()
WHERE
  id = $1
RETURNING *;

-- name: DeleteReserve :exec
DELETE FROM reserves
WHERE id = $1;
