-- name: CreatePaymentMethod :one
INSERT INTO payment_methods (
  machine_id, config_id, enabled
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetPaymentMethod :one
SELECT * FROM payment_methods
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetPaymentMethodByMachineIdAndConfigId :one
SELECT * FROM payment_methods
WHERE machine_id = $1 AND config_id = $2 AND deleted_at IS NULL LIMIT 1;

-- name: ListPaymentMethods :many
SELECT 
  pm.*,
  m.name AS machine_name,
  pc.name AS config_name,
  pc.method AS config_method
FROM payment_methods pm
JOIN machines m ON pm.machine_id = m.id
JOIN payment_method_configs pc ON pm.config_id = pc.id
WHERE pm.deleted_at IS NULL
  AND (sqlc.narg(machine_id)::bigint IS NULL OR pm.machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(config_id)::bigint IS NULL OR pm.config_id = sqlc.narg(config_id))
  AND (sqlc.narg(enabled)::bool IS NULL OR pm.enabled = sqlc.narg(enabled))
ORDER BY pm.id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdatePaymentMethod :one
UPDATE payment_methods
SET
  enabled = $2,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeletePaymentMethod :one
UPDATE payment_methods
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
