-- name: CreateMachineCamera :one
INSERT INTO machine_camera (
  machine_id, camera, status, current
) VALUES (
  $1, $2, $3, true
) RETURNING *;

-- name: GetLatestMachineCameraByMachineId :many
SELECT * FROM machine_camera
WHERE machine_id = $1 AND current = true;

-- name: UnsetLastMachineCameraByMachineId :exec
UPDATE machine_camera
SET current = false
WHERE machine_id = $1 AND camera = $2 AND current = true;

-- name: ListMachineCamerasByMachineId :many
SELECT * FROM machine_camera
WHERE machine_id = $1
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
