-- name: CreatePayment :one
INSERT INTO payments (
  transaction_id, payment_method_id, reference_token, amount, currency
) VALUES (
  $1, $2, $3, $4, $5
) RETURNING *;

-- name: GetPayment :one
SELECT * FROM payments
WHERE id = $1 LIMIT 1;

-- name: GetPaymentForUpdate :one
SELECT * FROM payments
WHERE id = $1 LIMIT 1
FOR NO KEY UPDATE;

-- name: GetPaymentByPaymentMethodIdAndReferenceToken :one
SELECT * FROM payments
WHERE payment_method_id = $1 AND reference_token = $2 LIMIT 1;

-- name: ListPayments :many
SELECT * FROM payments
WHERE (sqlc.narg(transaction_id)::bigint IS NULL OR transaction_id = sqlc.narg(transaction_id))
  AND (sqlc.narg(payment_method_id)::bigint IS NULL OR payment_method_id = sqlc.narg(payment_method_id))
  AND (sqlc.narg(status)::payment_status_enum IS NULL OR status = sqlc.narg(status))
ORDER BY created_at DESC
LIMIT sqlc.arg('limit')
OFFSET sqlc.arg('offset');

-- name: UpdatePayment :one
UPDATE payments
SET
  status = COALESCE(sqlc.narg(status), status),
  error_code = COALESCE(sqlc.narg(error_code), error_code),
  error_message = COALESCE(sqlc.narg(error_message), error_message),
  receipt = COALESCE(sqlc.narg(receipt), receipt),
  receipt_url = COALESCE(sqlc.narg(receipt_url), receipt_url),
  receipt_number = COALESCE(sqlc.narg(receipt_number), receipt_number),
  provider_payment_id = COALESCE(sqlc.narg(provider_payment_id), provider_payment_id),
  payment_intent_id = COALESCE(sqlc.narg(payment_intent_id), payment_intent_id),
  authorized_at = COALESCE(sqlc.narg(authorized_at), authorized_at),
  captured_at = COALESCE(sqlc.narg(captured_at), captured_at),
  failed_at = COALESCE(sqlc.narg(failed_at), failed_at),
  canceled_at = COALESCE(sqlc.narg(canceled_at), canceled_at),
  updated_at = now()
WHERE id = sqlc.arg(id)
RETURNING *;
