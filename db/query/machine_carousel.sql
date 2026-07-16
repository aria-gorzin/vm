-- name: CreateMachineCarousel :one
INSERT INTO machine_carousel (
  machine_id, number, status, front_column, goal_column, dutycycle, direction, driver_on, last_movement_error, position, last_home_time, last_trigger_time, enabled, current
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14
) RETURNING *;

-- name: GetLatestMachineCarouselByMachineId :many
SELECT * FROM machine_carousel
WHERE machine_id = $1 AND current = true;

-- name: UnsetLastMachineCarouselByMachineId :exec
UPDATE machine_carousel
SET current = false
WHERE machine_id = $1 AND number = $2 AND current = true;

-- name: ListMachineCarouselsByMachineId :many
SELECT * FROM machine_carousel
WHERE machine_id = $1
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: ListMachineCarouselsByMachineIdAndNumber :many
SELECT * FROM machine_carousel
WHERE machine_id = $1 AND number = $2
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
