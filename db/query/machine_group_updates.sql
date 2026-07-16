-- name: CreateMachineGroupUpdate :one
INSERT INTO machine_group_updates (
  machine_id,
  group_id,
  user_id
) VALUES (
  $1, $2, $3
) RETURNING *;

-- name: GetMachineGroupUpdate :one
SELECT * FROM machine_group_updates
WHERE id = $1 LIMIT 1;

-- name: ListMachineGroupUpdatesByMachineId :many
SELECT mgu.*,
       m.name AS machine_name,
       g.name AS group_name,
       u.name AS user_name
FROM machine_group_updates mgu
JOIN machines m ON mgu.machine_id = m.id
JOIN machine_groups g ON mgu.group_id = g.id
JOIN users u ON mgu.user_id = u.id
WHERE
  mgu.machine_id = sqlc.arg(machine_id)
ORDER BY mgu.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
