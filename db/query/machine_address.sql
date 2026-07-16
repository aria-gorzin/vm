-- name: CreateMachineAddress :one
INSERT INTO machine_addresses (
  machine_id,
  address,
  region,
  point
) VALUES (
  sqlc.arg(machine_id),
  sqlc.arg(address),
  sqlc.arg(region),
  ST_SetSRID(ST_MakePoint(sqlc.arg(longitude)::float8, sqlc.arg(latitude)::float8), 4326)
) RETURNING *;

-- name: GetMachineAddress :one
SELECT *, ST_X(point::geometry) AS longitude, ST_Y(point::geometry) AS latitude FROM machine_addresses
WHERE machine_id = $1 LIMIT 1;

-- name: UpdateMachineAddress :one
UPDATE machine_addresses
SET
  address = $2,
  region = $3,
  point = ST_SetSRID(ST_MakePoint(sqlc.arg(longitude)::float8, sqlc.arg(latitude)::float8), 4326),
  updated_at = now()
WHERE machine_id = $1
RETURNING *;

-- name: ListNearestMachines :many
SELECT 
  ma.*, 
  ST_X(ma.point::geometry) AS longitude, ST_Y(ma.point::geometry) AS latitude,
  m.name AS machine_name
FROM machine_addresses ma
JOIN machines m ON ma.machine_id = m.id
WHERE 
  m.client_id = $1
  AND m.enabled = true
  AND m.deleted_at IS NULL
  AND ST_Contains(ST_MakeEnvelope(sqlc.arg('min_longitude')::float8, sqlc.arg('min_latitude')::float8, sqlc.arg('max_longitude')::float8, sqlc.arg('max_latitude')::float8, 4326), ma.point)
ORDER BY ma.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: GetMachinesByRegion :many
SELECT 
  ma.*, 
  ST_X(ma.point::geometry) AS longitude, ST_Y(ma.point::geometry) AS latitude,
  m.name AS machine_name
FROM machine_addresses ma
JOIN machines m ON ma.machine_id = m.id
WHERE 
  m.client_id = $1
  AND m.deleted_at IS NULL
  AND ma.region = $2
ORDER BY ma.created_at DESC;
