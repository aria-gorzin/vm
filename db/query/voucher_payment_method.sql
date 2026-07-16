-- name: CreateVoucherPaymentMethod :one
INSERT INTO voucher_payment_methods (
  voucher_id, payment_method_id, count
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: CreateManyVoucherPaymentMethods :copyfrom
INSERT INTO voucher_payment_methods (
  voucher_id, payment_method_id, count
) VALUES (
  $1, $2, $3
);

-- name: GetVoucherPaymentMethod :one
SELECT * FROM voucher_payment_methods
WHERE id = $1 LIMIT 1;

-- name: GetVoucherPaymentMethodByVoucherIdAndPaymentMethodId :one
SELECT * FROM voucher_payment_methods
WHERE voucher_id = $1 AND payment_method_id = $2 LIMIT 1;

-- name: ListVoucherPaymentMethods :many
SELECT * FROM voucher_payment_methods
WHERE (sqlc.narg(voucher_id)::bigint IS NULL OR voucher_id = sqlc.narg(voucher_id))
  AND (sqlc.narg(payment_method_id)::bigint IS NULL OR payment_method_id = sqlc.narg(payment_method_id))
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateVoucherPaymentMethod :one
UPDATE voucher_payment_methods
SET
  count = $2,
  updated_at = now()
WHERE id = $1
RETURNING *;

-- name: DeleteVoucherPaymentMethod :exec
DELETE FROM voucher_payment_methods
WHERE id = $1;
