-- name: CreateMachine :one
INSERT INTO machines (
  client_id,
  group_id,
  name,
  vr_name,
  url,
  management_id,
  machine_type,
  layout_id,
  terminal_id,
  secret_encrypted,
  enabled
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11
) RETURNING *;

-- name: GetMachineDetails :one
SELECT
  m.*,
  c.name AS client_name,
  g.name AS group_name,
  ms.status,
  ms.error,
  ml.locked,
  mo.online AS online_status
FROM machines m
JOIN clients c ON m.client_id = c.id
JOIN machine_groups g ON m.group_id = g.id
JOIN machine_status ms ON m.id = ms.machine_id
JOIN machine_locks ml ON m.id = ml.machine_id AND ml.current = true
JOIN machine_onlines mo ON m.id = mo.machine_id AND mo.current = true
WHERE m.id = $1 AND m.deleted_at IS NULL LIMIT 1;

-- name: GetMachine :one
SELECT * FROM machines
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetMachineForUpdate :one
SELECT * FROM machines
WHERE id = $1 AND deleted_at IS NULL LIMIT 1
FOR NO KEY UPDATE;

-- name: GetMachineByUrl :one
SELECT * FROM machines
WHERE url = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetMachineByManagementId :one
SELECT * FROM machines
WHERE management_id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetMachineByVrName :one
SELECT * FROM machines
WHERE vr_name = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetMachineByClientIdAndName :one
SELECT * FROM machines
WHERE client_id = $1 AND name = $2 AND deleted_at IS NULL LIMIT 1;

-- name: ListMachines :many
SELECT
  m.*, c.name AS client_name, g.name AS group_name,
  ms.status,
  ms.error,
  ml.locked,
  mo.online AS online_status
FROM machines m
JOIN clients c ON m.client_id = c.id
JOIN machine_groups g ON m.group_id = g.id
JOIN machine_status ms ON m.id = ms.machine_id
JOIN machine_locks ml ON m.id = ml.machine_id AND ml.current = true
JOIN machine_onlines mo ON m.id = mo.machine_id AND mo.current = true
WHERE
  m.deleted_at IS NULL
  AND (sqlc.narg(client_id)::bigint IS NULL OR m.client_id = sqlc.narg(client_id))
  AND (sqlc.narg(group_id)::bigint IS NULL OR m.group_id = sqlc.narg(group_id))
  AND (sqlc.narg(machine_type)::machine_type_enum IS NULL OR m.machine_type = sqlc.narg(machine_type))
  AND (sqlc.narg(enabled)::bool IS NULL OR m.enabled = sqlc.narg(enabled))
  AND (sqlc.narg(search)::text IS NULL OR m.name ILIKE '%' || sqlc.narg(search) || '%')
ORDER BY m.id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateMachine :one
UPDATE machines
SET
  group_id = $2,
  name = $3,
  vr_name = $4,
  url = $5,
  management_id = $6,
  terminal_id = $7,
  enabled = $8,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteMachine :one
UPDATE machines
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
