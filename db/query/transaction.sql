-- name: CreateTransaction :one
INSERT INTO transactions (
  machine_id, abort_reason, type, in_cylinder_id, out_cylinder_id, retry_code
) VALUES (
  $1, $2, $3, $4, $5, $6
) RETURNING *;

-- name: GetTransaction :one
SELECT * FROM transactions
WHERE id = $1 LIMIT 1;

-- name: GetTransactionForUpdate :one
SELECT * FROM transactions
WHERE id = $1 LIMIT 1
FOR NO KEY UPDATE;

-- name: GetTransactionDetails :one
SELECT 
  t.*,
  c.name AS client_name,
  m.name AS machine_name,
  u1.name AS user_name,
  u2.name AS creator_name,
  c1.name AS in_cylinder_name,
  c1.image AS in_cylinder_image,
  c2.name AS out_cylinder_name,
  c2.image AS out_cylinder_image,
  tp.amount AS price_amount,
  tf.score AS feedback_score,
  ts.source AS transaction_source
FROM transactions t
JOIN machines m ON t.machine_id = m.id
JOIN clients c ON m.client_id = c.id
JOIN transaction_sources ts ON t.id = ts.transaction_id
LEFT JOIN users u1 ON ts.user_id = u1.id
LEFT JOIN users u2 ON ts.creator_id = u2.id
LEFT JOIN cylinders c1 ON t.in_cylinder_id = c1.id
LEFT JOIN cylinders c2 ON t.out_cylinder_id = c2.id
LEFT JOIN transaction_prices tp ON t.id = tp.transaction_id
LEFT JOIN transaction_feedbacks tf ON t.id = tf.transaction_id
WHERE t.id = $1 LIMIT 1;

-- name: ListTransactions :many
SELECT 
  t.*,
  c.name AS client_name,
  m.name AS machine_name,
  u1.name AS user_name,
  u2.name AS creator_name,
  c1.name AS in_cylinder_name,
  c1.image AS in_cylinder_image,
  c2.name AS out_cylinder_name,
  c2.image AS out_cylinder_image,
  tp.amount AS price_amount,
  tf.score AS feedback_score,
  ts.source AS transaction_source
FROM transactions t
JOIN machines m ON t.machine_id = m.id
JOIN clients c ON m.client_id = c.id
JOIN transaction_sources ts ON t.id = ts.transaction_id
LEFT JOIN users u1 ON ts.user_id = u1.id
LEFT JOIN users u2 ON ts.creator_id = u2.id
LEFT JOIN cylinders c1 ON t.in_cylinder_id = c1.id
LEFT JOIN cylinders c2 ON t.out_cylinder_id = c2.id
LEFT JOIN transaction_prices tp ON t.id = tp.transaction_id
LEFT JOIN transaction_feedbacks tf ON t.id = tf.transaction_id
WHERE
  (sqlc.narg(client_id)::bigint IS NULL OR c.id = sqlc.narg(client_id))
  AND (sqlc.narg(machine_id)::bigint IS NULL OR m.id = sqlc.narg(machine_id))
  AND (sqlc.narg(user_id)::bigint IS NULL OR u1.id = sqlc.narg(user_id))
  AND (sqlc.narg(creator_id)::bigint IS NULL OR u2.id = sqlc.narg(creator_id))
  AND (sqlc.narg(type)::transaction_type_enum IS NULL OR t.type = sqlc.narg(type))
  AND (sqlc.narg(status)::transaction_status_enum IS NULL OR t.status = sqlc.narg(status))
  AND (sqlc.narg(payment_status)::transaction_payment_status_enum IS NULL OR t.payment_status = sqlc.narg(payment_status))
  AND (sqlc.narg(delivery_status)::delivery_status_enum IS NULL OR t.delivery_status = sqlc.narg(delivery_status))
  AND (sqlc.narg(in_cylinder_id)::bigint IS NULL OR t.in_cylinder_id = sqlc.narg(in_cylinder_id))
  AND (sqlc.narg(out_cylinder_id)::bigint IS NULL OR t.out_cylinder_id = sqlc.narg(out_cylinder_id))
  AND (sqlc.narg(in_chamber_id)::bigint IS NULL OR t.in_chamber_id = sqlc.narg(in_chamber_id))
  AND (sqlc.narg(out_chamber_id)::bigint IS NULL OR t.out_chamber_id = sqlc.narg(out_chamber_id))
  AND (sqlc.narg(price_history_id)::bigint IS NULL OR tp.price_history_id = sqlc.narg(price_history_id))
  AND (sqlc.narg('from')::timestamptz IS NULL OR t.created_at >= sqlc.narg('from'))
  AND (sqlc.narg('to')::timestamptz IS NULL OR t.created_at <= sqlc.narg('to'))
ORDER BY t.created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdateTransaction :one
UPDATE transactions
SET
  abort_reason = COALESCE(sqlc.narg(abort_reason), abort_reason),
  in_cylinder_id = COALESCE(sqlc.narg(in_cylinder_id), in_cylinder_id),
  out_cylinder_id = COALESCE(sqlc.narg(out_cylinder_id), out_cylinder_id),
  in_chamber_id = COALESCE(sqlc.narg(in_chamber_id), in_chamber_id),
  out_chamber_id = COALESCE(sqlc.narg(out_chamber_id), out_chamber_id),
  requested_price = COALESCE(sqlc.narg(requested_price), requested_price),
  delivery_status = COALESCE(sqlc.narg(delivery_status), delivery_status),
  in_cylinder_status = COALESCE(sqlc.narg(in_cylinder_status), in_cylinder_status),
  payment_status = COALESCE(sqlc.narg(payment_status), payment_status),
  status = COALESCE(sqlc.narg(status), status),
  retry_code = COALESCE(sqlc.narg(retry_code), retry_code),
  updated_at = now()
WHERE
  id = sqlc.arg(id)
RETURNING *;
