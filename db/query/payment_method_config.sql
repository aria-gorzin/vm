-- name: CreatePaymentMethodConfig :one
INSERT INTO payment_method_configs (
  client_id, machine_group_id, name, method, is_cancelable, is_auto_refundable, refund_type, refund_limit_type, refund_limit_value, metadata_encrypted
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8, $9, $10
) RETURNING *;

-- name: GetPaymentMethodConfig :one
SELECT * FROM payment_method_configs
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetPaymentMethodConfigByClientId :one
SELECT * FROM payment_method_configs
WHERE client_id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetPaymentMethodConfigByMachineGroupId :one
SELECT * FROM payment_method_configs AS pmc
WHERE pmc.machine_group_id = $1 AND pmc.deleted_at IS NULL;

-- name: ListPaymentMethodConfigs :many
SELECT pmc.* FROM payment_method_configs
WHERE deleted_at IS NULL
  AND (sqlc.narg(client_id)::bigint IS NULL OR client_id = sqlc.narg(client_id))
  AND (sqlc.narg(machine_group_id)::bigint IS NULL OR machine_group_id = sqlc.narg(machine_group_id))
  AND (sqlc.narg(method)::payment_method_enum IS NULL OR method = sqlc.narg(method))
  AND (sqlc.narg(enabled)::bool IS NULL OR enabled = sqlc.narg(enabled))
  AND (sqlc.narg(name)::text IS NULL OR name ILIKE '%' || sqlc.narg(name) || '%')
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdatePaymentMethodConfig :one
UPDATE payment_method_configs
SET name = $2,
  method = $3,
  is_cancelable = $4,
  is_auto_refundable = $5,
  refund_type = $6,
  refund_limit_type = $7,
  refund_limit_value = $8,
  enabled = $9,
  metadata_encrypted = $10,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeletePaymentMethodConfig :one
UPDATE payment_method_configs
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
