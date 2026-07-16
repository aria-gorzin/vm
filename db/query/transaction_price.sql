-- name: CreateTransactionPrice :one
INSERT INTO transaction_prices (
  transaction_id, price_id, amount, currency
) VALUES (
  $1, $2, $3, $4
) RETURNING *;

-- name: GetTransactionPrice :one
SELECT * FROM transaction_prices
WHERE transaction_id = $1 LIMIT 1;
