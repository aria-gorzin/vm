package db

import (
	"context"

	"github.com/jackc/pgx/v5/pgtype"
)

// CreateTransactionTxParams starts a new transaction: the transaction row
// itself, its source, and the initial "create" action (+ optional user event).
type CreateTransactionTxParams struct {
	CreateTransaction CreateTransactionParams
	Source            TransactionSourceEnum
	SourceUserID      pgtype.Int8
	SourceCreatorID   pgtype.Int8
	ActionStatus      TransactionActionStatusEnum
	ActionError       pgtype.Text
	ActionMetadata    []byte
	UserEvent         *MachineEventInput
}

// CreateTransactionTxResult is the outcome of CreateTransactionTx.
type CreateTransactionTxResult struct {
	Transaction Transaction
	Source      TransactionSource
	Action      TransactionAction
	UserEvent   *MachineEvent
}

func (store *SQLStore) TransactionCreateTx(ctx context.Context, arg CreateTransactionTxParams) (CreateTransactionTxResult, error) {
	var result CreateTransactionTxResult

	err := store.execTx(ctx, func(q *Queries) error {
		var err error

		result.Transaction, err = q.CreateTransaction(ctx, arg.CreateTransaction)
		if err != nil {
			return err
		}

		result.Source, err = q.CreateTransactionSource(ctx, CreateTransactionSourceParams{
			TransactionID: result.Transaction.ID,
			Source:        arg.Source,
			UserID:        arg.SourceUserID,
			CreatorID:     arg.SourceCreatorID,
		})
		if err != nil {
			return err
		}

		result.Action, err = q.CreateTransactionAction(ctx, CreateTransactionActionParams{
			TransactionID: result.Transaction.ID,
			Action:        TransactionActionEnumCreate,
			Status:        arg.ActionStatus,
			Error:         arg.ActionError,
			Metadata:      arg.ActionMetadata,
		})
		if err != nil {
			return err
		}

		if arg.UserEvent != nil {
			event, err := q.recordMachineEvent(ctx, result.Transaction.ID, string(TransactionActionEnumCreate), *arg.UserEvent)
			if err != nil {
				return err
			}
			result.UserEvent = &event
		}

		return nil
	})

	return result, err
}
