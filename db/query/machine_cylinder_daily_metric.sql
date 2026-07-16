-- name: CreateMachineCylinderDailyMetric :one
INSERT INTO machine_cylinder_daily_metrics (
  machine_id, cylinder_id, date, available_seconds, unavailable_seconds, min_quantity, max_quantity, min_purchasable, max_purchasable, min_exchangeable, max_exchangeable
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11
)
RETURNING *;

-- name: GetMachineCylinderDailyMetricById :one
SELECT * FROM machine_cylinder_daily_metrics
WHERE id = $1 LIMIT 1;

-- name: GetMachineCylinderDailyMetricByMachineIdAndCylinderId :many
SELECT * FROM machine_cylinder_daily_metrics
WHERE machine_id = $1 AND cylinder_id = $2
ORDER BY date DESC;

-- name: GetMachineCylinderDailyMetricByMachineId :many
SELECT * FROM machine_cylinder_daily_metrics
WHERE machine_id = $1
ORDER BY date DESC;

-- name: ListMachineCylinderDailyMetrics :many
SELECT 
  mcdm.*,
  m.name AS machine_name,
  cy.name AS cylinder_name,
  c.name AS client_name
FROM machine_cylinder_daily_metrics mcdm
JOIN machines m ON mcdm.machine_id = m.id
JOIN cylinders cy ON mcdm.cylinder_id = cy.id
JOIN clients c ON m.client_id = c.id
WHERE (sqlc.narg(client_id)::bigint IS NULL OR c.id = sqlc.narg(client_id))
  AND (sqlc.narg(machine_id)::bigint IS NULL OR m.id = sqlc.narg(machine_id))
  AND (sqlc.narg(cylinder_id)::bigint IS NULL OR cy.id = sqlc.narg(cylinder_id))
  AND (sqlc.narg('from')::date IS NULL OR mcdm.date >= sqlc.narg('from'))
  AND (sqlc.narg('to')::date IS NULL OR mcdm.date <= sqlc.narg('to'))
ORDER BY mcdm.date DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');
