-- name: CreateCounter :one
INSERT INTO counters (
  type, count
) VALUES (
  $1, $2
) RETURNING *;

-- name: GetCounterByType :one
SELECT * FROM counters
WHERE type = $1 LIMIT 1;

-- name: IncrementCounter :one
UPDATE counters SET count = count + sqlc.arg(amount) WHERE type = sqlc.arg(type) RETURNING *;
