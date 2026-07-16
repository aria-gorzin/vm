-- name: CreateMachineGroup :one
INSERT INTO machine_groups (
  client_id,
  name
) VALUES (
  $1, $2
) RETURNING *;

-- name: GetMachineGroup :one
SELECT * FROM machine_groups
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetClientMachineGroups :many
SELECT * FROM machine_groups
WHERE client_id = $1 AND deleted_at IS NULL;

-- name: ListMachineGroups :many
SELECT * FROM machine_groups
WHERE
  deleted_at IS NULL
  AND (sqlc.narg(client_id)::bigint IS NULL OR client_id = sqlc.narg(client_id))
  AND (sqlc.narg(search)::text IS NULL OR name ILIKE '%' || sqlc.narg(search) || '%')
ORDER BY id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateMachineGroup :one
UPDATE machine_groups
SET
  name = $2,
  updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteMachineGroup :one
UPDATE machine_groups
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
