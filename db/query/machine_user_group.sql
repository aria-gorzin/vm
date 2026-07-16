-- name: CreateMachineUserGroup :one
INSERT INTO machine_user_groups (
  user_group_id, machine_group_id
) VALUES (
  $1, $2
) RETURNING *;

-- name: GetMachineUserGroup :one
SELECT * FROM machine_user_groups
WHERE id = $1 LIMIT 1;

-- name: GetMachineUserGroupByUserGroupIdAndMachineGroupId :one
SELECT * FROM machine_user_groups
WHERE user_group_id = $1 AND machine_group_id = $2 LIMIT 1;

-- name: ListMachineUserGroups :many
SELECT 
  mug.*,
  ug.name AS user_group_name,
  mg.name AS machine_group_name
FROM machine_user_groups mug
LEFT JOIN user_groups ug ON mug.user_group_id = ug.id
LEFT JOIN machine_groups mg ON mug.machine_group_id = mg.id
WHERE
  (sqlc.narg(user_group_id)::bigint IS NULL OR mug.user_group_id = sqlc.narg(user_group_id))
  AND (sqlc.narg(machine_group_id)::bigint IS NULL OR mug.machine_group_id = sqlc.narg(machine_group_id))
ORDER BY mug.id
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: GetMachineGroupUserGroups :many
SELECT
  ug.*
FROM user_groups ug
JOIN machine_user_groups mug ON ug.id = mug.user_group_id
WHERE mug.machine_group_id = $1 AND ug.deleted_at IS NULL;

-- name: GetUserGroupMachineGroups :many
SELECT
  mg.*
FROM machine_groups mg
JOIN machine_user_groups mug ON mg.id = mug.machine_group_id
WHERE mug.user_group_id = $1 AND mg.deleted_at IS NULL;

-- name: DeleteMachineUserGroup :exec
DELETE FROM machine_user_groups
WHERE id = $1;
