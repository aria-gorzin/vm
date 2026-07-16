-- name: CreateMachineDailyMetric :one
INSERT INTO machine_daily_metrics (
  machine_id, date, available_seconds, unavailable_seconds, transaction_count, successful_transaction_count, failed_transaction_count, revenue_amount
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8
) 
RETURNING *;

-- name: GetMachineDailyMetricById :one
SELECT * FROM machine_daily_metrics
WHERE id = $1 LIMIT 1;

-- name: GetMachineDailyMetricByMachineIdAndDate :one
SELECT mdm.*, m.name AS machine_name, c.name AS client_name
FROM machine_daily_metrics mdm
JOIN machines m ON mdm.machine_id = m.id
JOIN clients c ON m.client_id = c.id
WHERE mdm.machine_id = $1 AND mdm.date = $2 LIMIT 1;

-- name: ListMachineDailyMetrics :many
SELECT 
  mdm.*,
  m.name AS machine_name,
  c.name AS client_name
FROM machine_daily_metrics mdm
JOIN machines m ON mdm.machine_id = m.id
JOIN clients c ON m.client_id = c.id
WHERE (sqlc.narg(client_id)::bigint IS NULL OR m.client_id = sqlc.narg(client_id))
  AND (sqlc.narg(machine_id)::bigint IS NULL OR mdm.machine_id = sqlc.narg(machine_id))
  AND (sqlc.narg('from')::date IS NULL OR mdm.date >= sqlc.narg('from'))
  AND (sqlc.narg('to')::date IS NULL OR mdm.date <= sqlc.narg('to'))
ORDER BY mdm.date DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
