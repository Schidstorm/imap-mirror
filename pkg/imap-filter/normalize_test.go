package imap_filter

import (
	"testing"

	"github.com/emersion/go-imap"
	"github.com/stretchr/testify/assert"
)

func TestSubjectIsNormalized(t *testing.T) {
	msg, err := fromImapMessage(&imap.Message{
		Envelope: &imap.Envelope{Subject: "jetzt verfu\u0308gbar"},
	})

	assert.NoError(t, err)
	assert.Equal(t, "jetzt verf\u00fcgbar", msg.Subject)
}
