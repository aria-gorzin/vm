-- name: CreateWishlist :one
INSERT INTO wishlists (
  user_id, cylinder_id, machine_id
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetWishlist :one
SELECT * FROM wishlists
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetWishlistByUserIdAndCylinderIdAndMachineId :one
SELECT * FROM wishlists
WHERE user_id = $1 AND cylinder_id = $2 AND machine_id = $3 AND deleted_at IS NULL LIMIT 1;

-- name: ListWishlists :many
SELECT * FROM wishlists
WHERE
  deleted_at IS NULL
  AND (sqlc.narg(user_id)::bigint IS NULL OR user_id = sqlc.narg(user_id))
  AND (sqlc.narg(cylinder_id)::bigint IS NULL OR cylinder_id = sqlc.narg(cylinder_id))
  AND (sqlc.narg(machine_id)::bigint IS NULL OR machine_id = sqlc.narg(machine_id))
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: SoftDeleteWishlist :one
UPDATE wishlists
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
