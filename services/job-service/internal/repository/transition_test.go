package repository

import (
	"testing"

	"github.com/neroki/perodua-qms/services/job-service/internal/model"
)

func TestAllowedNext_AssignedToInProgress(t *testing.T) {
	if !allowedNext(model.JobStatusAssigned, model.JobStatusInProgress) {
		t.Fatalf("expected allowed transition")
	}
}

func TestAllowedNext_DoneIsTerminal(t *testing.T) {
	if allowedNext(model.JobStatusDone, model.JobStatusInProgress) {
		t.Fatalf("expected terminal state")
	}
}
