-- name: CreateMachineConfig :one
INSERT INTO machine_configs (
  scope,
  client_id,
  machine_group_id,
  machine_id,
  custom_context,
  currency,
  locale,
  lock_message,
  support_phone_number,
  support_email,
  receipt_header,
  receipt_footer,
  receipt_vat,
  receipt_bottles,
  detection_url,
  max_credit,
  ignore_zero_payments,
  default_pin_length,
  delivery_door_count,
  detection_door_count,
  metadata
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, $20, $21
) RETURNING *;

-- name: GetMachineConfigForUpdate :one
SELECT * FROM machine_configs
WHERE id = $1 AND deleted_at IS NULL LIMIT 1
FOR NO KEY UPDATE;

-- name: GetMachineGroupConfigs :many
SELECT * FROM machine_configs mc
JOIN machine_groups mg ON mc.client_id = mg.client_id
WHERE mc.deleted_at IS NULL
  AND mg.id = $1
  AND (
    (mc.client_id = mg.client_id AND mc.machine_group_id IS NULL AND mc.machine_id IS NULL)
    OR (mc.machine_group_id = mg.id AND mc.machine_id IS NULL)
  );

-- name: GetClientConfigs :many
SELECT * FROM machine_configs mc
WHERE mc.deleted_at IS NULL
  AND mc.client_id = $1
  AND mc.machine_group_id IS NULL
  AND mc.machine_id IS NULL;

-- name: GetMachineConfigs :many
SELECT * FROM machine_configs mc
JOIN machines m ON mc.client_id = m.client_id
WHERE mc.deleted_at IS NULL
  AND m.id = $1
  AND (
    (mc.client_id = m.client_id AND mc.machine_group_id IS NULL AND mc.machine_id IS NULL)
    OR (mc.machine_group_id = m.machine_group_id AND mc.machine_id IS NULL)
    OR (mc.machine_id = m.id)
  );

-- name: UpdateMachineConfig :one
UPDATE machine_configs
SET
  scope = $2,
  custom_context = $3,
  currency = $4,
  locale = $5,
  lock_message = $6,
  support_phone_number = $7,
  support_email = $8,
  receipt_header = $9,
  receipt_footer = $10,
  receipt_vat = $11,
  receipt_bottles = $12,
  detection_url = $13,
  max_credit = $14,
  ignore_zero_payments = $15,
  default_pin_length = $16,
  delivery_door_count = $17,
  detection_door_count = $18,
  metadata = $19,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteMachineConfig :one
UPDATE machine_configs
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
