-- name: CreateMachinePart :one
INSERT INTO machine_parts (
  machine_id, part_version_id, part_number
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetMachinePart :one
SELECT * FROM machine_parts
WHERE id = $1 LIMIT 1;

-- name: GetMachinePartByMachineIdAndPartVersionIdAndPartNumber :one
SELECT * FROM machine_parts
WHERE machine_id = $1 AND part_version_id = $2 AND part_number = $3 LIMIT 1;

-- name: ListMachineParts :many
SELECT 
  mp.*,
  m.name AS machine_name,
  pv.version AS part_version,
  p.name AS part_name
FROM machine_parts mp
JOIN machines m ON mp.machine_id = m.id
JOIN part_versions pv ON mp.part_version_id = pv.id
JOIN parts p ON pv.part_id = p.id
WHERE m.deleted_at IS NULL
  AND p.deleted_at IS NULL
  AND (sqlc.narg(machine_id)::bigint IS NULL OR mp.machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(part_version_id)::bigint IS NULL OR mp.part_version_id = sqlc.narg(part_version_id))
ORDER BY mp.id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: DeleteMachinePart :exec
DELETE FROM machine_parts
WHERE id = $1;
