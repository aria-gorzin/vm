-- name: CreateVoucher :one
INSERT INTO vouchers (
  price_id, machine_group_id, amount, reason, count, code, can_stack, enabled, schedule_id
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8, $9
) RETURNING *;

-- name: GetVoucher :one
SELECT * FROM vouchers
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetVoucherForUpdate :one
SELECT * FROM vouchers
WHERE id = $1 AND deleted_at IS NULL LIMIT 1
FOR NO KEY UPDATE;

-- name: GetVoucherByCode :one
SELECT * FROM vouchers
WHERE code = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetVoucherByPriceIdAndScheduleIdAndCode :one
SELECT * FROM vouchers
WHERE price_id = $1 AND schedule_id = $2 AND code = $3 AND deleted_at IS NULL LIMIT 1;

-- name: ListVouchers :many
SELECT * FROM vouchers
WHERE deleted_at IS NULL
  AND (sqlc.narg(machine_group_id)::bigint IS NULL OR machine_group_id = sqlc.narg(machine_group_id))
  AND (sqlc.narg(schedule_id)::bigint IS NULL OR schedule_id = sqlc.narg(schedule_id))
  AND (sqlc.narg(price_id)::bigint IS NULL OR price_id = sqlc.narg(price_id))
  AND (sqlc.narg(code)::varchar IS NULL OR code = sqlc.narg(code))
  AND (sqlc.narg(enabled)::bool IS NULL OR enabled = sqlc.narg(enabled))
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateVoucher :one
UPDATE vouchers
SET
  amount = $2,
  reason = $3,
  count = $4,
  code = $5,
  can_stack = $6,
  enabled = $7,
  schedule_id = $8,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: IncrementVoucherUsedCount :one
UPDATE vouchers SET used_count = used_count + 1, updated_at = now() WHERE id = $1 AND deleted_at IS NULL RETURNING *;

-- name: SoftDeleteVoucher :one
UPDATE vouchers
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
