package db

import "context"

// SetScoreTxParams records the set_score action and creates the
// transaction_feedbacks row it initiates.
type SetScoreTxParams struct {
	TransactionActionTxParams
	Feedback CreateTransactionFeedbackParams
}

// SetScoreTxResult is the outcome of TransactionSetScoreTx.
type SetScoreTxResult struct {
	TransactionActionTxResult
	Feedback TransactionFeedback
}

func (store *SQLStore) TransactionSetScoreTx(ctx context.Context, arg SetScoreTxParams) (SetScoreTxResult, error) {
	var result SetScoreTxResult

	err := store.execTx(ctx, func(q *Queries) error {
		var err error

		result.Transaction, err = q.UpdateTransaction(ctx, arg.UpdateTransaction)
		if err != nil {
			return err
		}

		result.Action, err = q.CreateTransactionAction(ctx, CreateTransactionActionParams{
			TransactionID: arg.UpdateTransaction.ID,
			Action:        TransactionActionEnumSetScore,
			Status:        arg.ActionStatus,
			Error:         arg.ActionError,
			Metadata:      arg.ActionMetadata,
		})
		if err != nil {
			return err
		}

		result.Feedback, err = q.CreateTransactionFeedback(ctx, arg.Feedback)
		if err != nil {
			return err
		}

		if arg.UserEvent != nil {
			event, err := q.recordMachineEvent(ctx, arg.UpdateTransaction.ID, string(TransactionActionEnumSetScore), *arg.UserEvent)
			if err != nil {
				return err
			}
			result.UserEvent = &event
		}

		return nil
	})

	return result, err
}
