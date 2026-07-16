-- name: CreateFixRequest :one
INSERT INTO fix_requests (
  created_by_id, assigned_to_id, machine_id, machine_part_id, status, notes, issue, action, document
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8, $9
) RETURNING *;

-- name: GetFixRequest :one
SELECT * FROM fix_requests
WHERE id = $1 AND deleted_at IS NULL LIMIT 1;

-- name: GetFixRequestDetails :one
SELECT
  fr.*,
  m.name AS machine_name,
  pv.version AS machine_part_version,
  p.name AS machine_part_name,
  u1.name AS created_by_name,
  u2.name AS assigned_to_name
FROM fix_requests fr
LEFT JOIN machines m ON fr.machine_id = m.id
LEFT JOIN machine_parts mp ON fr.machine_part_id = mp.id
LEFT JOIN part_versions pv ON mp.part_version_id = pv.id
LEFT JOIN parts p ON pv.part_id = p.id
LEFT JOIN users u1 ON fr.created_by_id = u1.id
LEFT JOIN users u2 ON fr.assigned_to_id = u2.id
WHERE fr.id = $1 AND fr.deleted_at IS NULL LIMIT 1;

-- name: GetFixRequestForUpdate :one
SELECT * FROM fix_requests
WHERE id = $1 AND deleted_at IS NULL LIMIT 1
FOR NO KEY UPDATE;

-- name: ListFixRequests :many
SELECT
  fr.id, fr.status, fr.issue, fr.machine_id,
  m.name AS machine_name,
  pv.version AS machine_part_version,
  p.name AS machine_part_name,
  u1.name AS created_by_name,
  u2.name AS assigned_to_name
FROM fix_requests fr
LEFT JOIN machines m ON fr.machine_id = m.id
LEFT JOIN machine_parts mp ON fr.machine_part_id = mp.id
LEFT JOIN part_versions pv ON mp.part_version_id = pv.id
LEFT JOIN parts p ON pv.part_id = p.id
LEFT JOIN users u1 ON fr.created_by_id = u1.id
LEFT JOIN users u2 ON fr.assigned_to_id = u2.id
WHERE fr.deleted_at IS NULL
  AND (sqlc.narg(machine_id)::bigint IS NULL OR fr.machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg(machine_part_id)::bigint IS NULL OR fr.machine_part_id = sqlc.narg(machine_part_id))
  AND (sqlc.narg(status)::fix_request_status_enum IS NULL OR fr.status = sqlc.narg(status))
  AND (sqlc.narg(created_by_id)::bigint IS NULL OR fr.created_by_id = sqlc.narg(created_by_id))
  AND (sqlc.narg(assigned_to_id)::bigint IS NULL OR fr.assigned_to_id = sqlc.narg(assigned_to_id))
ORDER BY fr.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateFixRequest :one
UPDATE fix_requests
SET 
    assigned_to_id = $2,
    status = $3,
    notes = $4,
    issue = $5,
    action = $6,
    document = $7,
    resolved_at = $8,
    updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteFixRequest :one
UPDATE fix_requests
SET deleted_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
