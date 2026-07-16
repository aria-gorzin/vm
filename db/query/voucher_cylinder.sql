-- name: CreateVoucherCylinder :one
INSERT INTO voucher_cylinders (
  voucher_id, cylinder_id, count
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: CreateManyVoucherCylinders :copyfrom
INSERT INTO voucher_cylinders (
  voucher_id, cylinder_id, count
) VALUES (
  $1, $2, $3
);

-- name: GetVoucherCylinder :one
SELECT * FROM voucher_cylinders
WHERE id = $1 LIMIT 1;

-- name: GetVoucherCylinderByVoucherIdAndCylinderId :one
SELECT * FROM voucher_cylinders
WHERE voucher_id = $1 AND cylinder_id = $2 LIMIT 1;

-- name: ListVoucherCylinders :many
SELECT * FROM voucher_cylinders
WHERE (sqlc.narg(voucher_id)::bigint IS NULL OR voucher_id = sqlc.narg(voucher_id))
  AND (sqlc.narg(cylinder_id)::bigint IS NULL OR cylinder_id = sqlc.narg(cylinder_id))
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateVoucherCylinder :one
UPDATE voucher_cylinders
SET 
  count = $2,
  updated_at = now()
WHERE id = $1
RETURNING *;

-- name: DeleteVoucherCylinder :exec
DELETE FROM voucher_cylinders
WHERE id = $1;
