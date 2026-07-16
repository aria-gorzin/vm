-- name: CreateInventorySyncConfig :one
INSERT INTO inventory_sync_configs (
  client_id, machine_group_id, machine_id, enabled, url, api_key_secret_encrypted, username_secret_encrypted, password_secret_encrypted
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8
) RETURNING *;

-- name: GetInventorySyncConfigByClientId :one
SELECT * FROM inventory_sync_configs isc
WHERE isc.deleted_at IS NULL
  AND isc.client_id = $1
  AND isc.machine_group_id IS NULL
  AND isc.machine_id IS NULL;

-- name: GetInventorySyncConfigByMachineGroupId :many
SELECT * FROM inventory_sync_configs isc
JOIN machine_groups mg ON isc.client_id = mg.client_id
WHERE isc.deleted_at IS NULL
  AND mg.id = $1
  AND (
    (isc.client_id = mg.client_id AND isc.machine_group_id IS NULL AND isc.machine_id IS NULL)
    OR (isc.machine_group_id = mg.id AND isc.machine_id IS NULL)
  );

-- name: GetInventorySyncConfigByMachineId :many
SELECT * FROM inventory_sync_configs isc
JOIN machines m ON isc.client_id = m.client_id
WHERE isc.deleted_at IS NULL
  AND m.id = $1
  AND (
    (isc.client_id = m.client_id AND isc.machine_group_id IS NULL AND isc.machine_id IS NULL)
    OR (isc.machine_group_id = m.machine_group_id AND isc.machine_id IS NULL)
    OR (isc.machine_id = m.id)
  );

-- name: ListInventorySyncConfigs :many
SELECT * FROM inventory_sync_configs
WHERE deleted_at IS NULL
  AND (sqlc.narg(client_id)::bigint IS NULL OR client_id = sqlc.narg(client_id))
  AND (sqlc.narg(machine_id)::bigint IS NULL OR machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(machine_group_id)::bigint IS NULL OR machine_group_id = sqlc.narg(machine_group_id))
  AND (sqlc.narg(enabled)::bool IS NULL OR enabled = sqlc.narg(enabled))
ORDER BY id;

-- name: UpdateInventorySyncConfig :one
UPDATE inventory_sync_configs
SET
  enabled = $2,
  url = $3,
  api_key_secret_encrypted = $4,
  username_secret_encrypted = $5,
  password_secret_encrypted = $6,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteInventorySyncConfig :one
UPDATE inventory_sync_configs
SET deleted_at = now(),
    updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
