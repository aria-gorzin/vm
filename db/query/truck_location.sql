-- name: CreateTruckLocation :one
INSERT INTO truck_locations (
  truck_id, point
) VALUES (
  sqlc.arg(truck_id), ST_SetSRID(ST_MakePoint(sqlc.arg(longitude)::float8, sqlc.arg(latitude)::float8), 4326)
) RETURNING *;

-- name: GetLatestTruckLocationByTruckId :one
SELECT *, ST_X(point::geometry) AS longitude, ST_Y(point::geometry) AS latitude FROM truck_locations
WHERE truck_id = $1
ORDER BY created_at DESC LIMIT 1;

-- name: ListTruckLocationsByTruckId :many
SELECT *, ST_X(point::geometry) AS longitude, ST_Y(point::geometry) AS latitude FROM truck_locations
WHERE truck_id = sqlc.arg(truck_id)
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
