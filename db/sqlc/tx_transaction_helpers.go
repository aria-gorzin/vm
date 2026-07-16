package db

import (
	"context"

	"github.com/jackc/pgx/v5/pgtype"
)

// MachineEventInput describes a machine_events row to be recorded alongside a
// transaction action. The Action string is filled in by the caller from the
// transaction_action_enum value, so it doesn't need to be repeated here.
type MachineEventInput struct {
	MachineID   int64
	LoadID      pgtype.Int8
	UserID      pgtype.Int8
	Type        MachineEventTypeEnum
	Description pgtype.Text
	Error       pgtype.Text
	Metadata    []byte
}

// recordMachineEvent creates a machine_events row and folds it into the
// machine's current status: last_event tracks the most recent action, and
// transaction_id keeps machine_status pointed at the transaction it's
// currently servicing.
func (q *Queries) recordMachineEvent(ctx context.Context, transactionID int64, action string, in MachineEventInput) (MachineEvent, error) {
	event, err := q.CreateMachineEvent(ctx, CreateMachineEventParams{
		MachineID:     in.MachineID,
		LoadID:        in.LoadID,
		TransactionID: pgtype.Int8{Int64: transactionID, Valid: true},
		UserID:        in.UserID,
		Type:          in.Type,
		Action:        action,

		Error:    in.Error,
		Metadata: in.Metadata,
	})
	if err != nil {
		return MachineEvent{}, err
	}

	status, err := q.GetMachineStatusByMachineIdForUpdate(ctx, in.MachineID)
	if err != nil {
		return event, err
	}

	_, err = q.UpdateMachineStatus(ctx, UpdateMachineStatusParams{
		ID:     status.ID,
		Status: status.Status,
		Error:  status.Error,
	})
	if err != nil {
		return event, err
	}

	return event, nil
}

// ChamberEditInput bundles a chamber content update with the inventory_events
// row ("chamber history") that records why it changed.
type ChamberEditInput struct {
	UpdateChamber  UpdateChamberParams
	InventoryEvent CreateInventoryEventParams
}

// ChamberEditResult is the outcome of editChamber.
type ChamberEditResult struct {
	Chamber        Chamber
	InventoryEvent InventoryEvent
}

// editChamber updates a chamber's contents and records the corresponding
// inventory_events history row. Every chamber content change must go through
// here so the history stays in sync with the chamber's current state.
func (q *Queries) editChamber(ctx context.Context, arg ChamberEditInput) (ChamberEditResult, error) {
	var result ChamberEditResult
	var err error

	result.Chamber, err = q.UpdateChamber(ctx, arg.UpdateChamber)
	if err != nil {
		return ChamberEditResult{}, err
	}

	result.InventoryEvent, err = q.CreateInventoryEvent(ctx, arg.InventoryEvent)
	if err != nil {
		return ChamberEditResult{}, err
	}

	return result, nil
}
