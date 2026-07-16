package db

import "context"

// ChamberTransactionActionTxParams is shared by transaction actions that may
// also change a chamber's contents. Chamber is optional: it's only set when
// the chamber door actually opened during this action.
type ChamberTransactionActionTxParams struct {
	TransactionActionTxParams
	Chamber *ChamberEditInput
}

// ChamberTransactionActionTxResult is the outcome of a
// ChamberTransactionActionTxParams-shaped Tx.
type ChamberTransactionActionTxResult struct {
	TransactionActionTxResult
	Chamber *ChamberEditResult
}

func (store *SQLStore) chamberTransactionActionTx(ctx context.Context, action TransactionActionEnum, arg ChamberTransactionActionTxParams) (ChamberTransactionActionTxResult, error) {
	var result ChamberTransactionActionTxResult

	err := store.execTx(ctx, func(q *Queries) error {
		var err error

		result.Transaction, err = q.UpdateTransaction(ctx, arg.UpdateTransaction)
		if err != nil {
			return err
		}

		result.Action, err = q.CreateTransactionAction(ctx, CreateTransactionActionParams{
			TransactionID: arg.UpdateTransaction.ID,
			Action:        action,
			Status:        arg.ActionStatus,
			Error:         arg.ActionError,
			Metadata:      arg.ActionMetadata,
		})
		if err != nil {
			return err
		}

		if arg.Chamber != nil {
			chamber, err := q.editChamber(ctx, *arg.Chamber)
			if err != nil {
				return err
			}
			result.Chamber = &chamber
		}

		if arg.UserEvent != nil {
			event, err := q.recordMachineEvent(ctx, arg.UpdateTransaction.ID, string(action), *arg.UserEvent)
			if err != nil {
				return err
			}
			result.UserEvent = &event
		}

		return nil
	})

	return result, err
}

// OpenEmptyChamberTxParams additionally records a server-side event alongside
// the user action, since opening the chamber is a physical action the
// machine performs on the user's behalf.
type OpenEmptyChamberTxParams struct {
	ChamberTransactionActionTxParams
	ServerEvent *MachineEventInput
}

// OpenEmptyChamberTxResult is the outcome of TransactionOpenEmptyChamberTx.
type OpenEmptyChamberTxResult struct {
	ChamberTransactionActionTxResult
	ServerEvent *MachineEvent
}

func (store *SQLStore) TransactionOpenEmptyChamberTx(ctx context.Context, arg OpenEmptyChamberTxParams) (OpenEmptyChamberTxResult, error) {
	var result OpenEmptyChamberTxResult

	err := store.execTx(ctx, func(q *Queries) error {
		var err error

		result.Transaction, err = q.UpdateTransaction(ctx, arg.UpdateTransaction)
		if err != nil {
			return err
		}

		result.Action, err = q.CreateTransactionAction(ctx, CreateTransactionActionParams{
			TransactionID: arg.UpdateTransaction.ID,
			Action:        TransactionActionEnumOpenEmptyChamber,
			Status:        arg.ActionStatus,
			Error:         arg.ActionError,
			Metadata:      arg.ActionMetadata,
		})
		if err != nil {
			return err
		}

		if arg.Chamber != nil {
			chamber, err := q.editChamber(ctx, *arg.Chamber)
			if err != nil {
				return err
			}
			result.Chamber = &chamber
		}

		if arg.UserEvent != nil {
			event, err := q.recordMachineEvent(ctx, arg.UpdateTransaction.ID, string(TransactionActionEnumOpenEmptyChamber), *arg.UserEvent)
			if err != nil {
				return err
			}
			result.UserEvent = &event
		}

		if arg.ServerEvent != nil {
			event, err := q.recordMachineEvent(ctx, arg.UpdateTransaction.ID, string(TransactionActionEnumOpenEmptyChamber), *arg.ServerEvent)
			if err != nil {
				return err
			}
			result.ServerEvent = &event
		}

		return nil
	})

	return result, err
}

func (store *SQLStore) TransactionDetectInsertedCylinderTx(ctx context.Context, arg ChamberTransactionActionTxParams) (ChamberTransactionActionTxResult, error) {
	return store.chamberTransactionActionTx(ctx, TransactionActionEnumDetectInsertedCylinder, arg)
}

func (store *SQLStore) TransactionDeliveryTx(ctx context.Context, arg ChamberTransactionActionTxParams) (ChamberTransactionActionTxResult, error) {
	return store.chamberTransactionActionTx(ctx, TransactionActionEnumDelivery, arg)
}

func (store *SQLStore) TransactionReturnCylinderTx(ctx context.Context, arg ChamberTransactionActionTxParams) (ChamberTransactionActionTxResult, error) {
	return store.chamberTransactionActionTx(ctx, TransactionActionEnumReturnCylinder, arg)
}
