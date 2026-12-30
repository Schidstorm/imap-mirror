package imap_client

import (
	"net"
	"testing"
	"time"

	"github.com/emersion/go-imap"
	"github.com/emersion/go-imap/backend"
	"github.com/emersion/go-imap/backend/memory"
	"github.com/emersion/go-imap/client"
	"github.com/emersion/go-imap/server"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

type updatingBackend struct {
	*memory.Backend
	updates chan backend.Update
}

func (b *updatingBackend) Updates() <-chan backend.Update {
	return b.updates
}

func startTestServer(t *testing.T) (*server.Server, *updatingBackend, *Connection) {
	be := &updatingBackend{Backend: memory.New(), updates: make(chan backend.Update)}
	srv := server.New(be)
	srv.AllowInsecureAuth = true

	listener, err := net.Listen("tcp", "127.0.0.1:0")
	require.NoError(t, err)
	go srv.Serve(listener)
	t.Cleanup(func() { srv.Close() })

	conn := NewConnection(ConnectionParams{
		ImapAddr:     listener.Addr().String(),
		ImapUsername: "username",
		ImapPassword: "password",
	})
	conn.dial = client.Dial
	require.NoError(t, conn.Open())
	return srv, be, conn
}

func dropConnections(t *testing.T, srv *server.Server, conn *Connection) {
	lost := conn.imapClient.LoggedOut()
	srv.ForEachConn(func(c server.Conn) { c.Close() })
	select {
	case <-lost:
	case <-time.After(5 * time.Second):
		t.Fatal("connection was not dropped")
	}
}

func TestReconnectAfterLostConnection(t *testing.T) {
	srv, _, conn := startTestServer(t)

	_, err := conn.Select("INBOX", true)
	require.NoError(t, err)

	dropConnections(t, srv, conn)
	_, err = conn.List("", "*")
	assert.NoError(t, err)

	dropConnections(t, srv, conn)
	seqset := new(imap.SeqSet)
	seqset.AddRange(1, 0)
	messages, err := conn.UidFetch(seqset, FetchItems)
	assert.NoError(t, err)
	assert.Len(t, messages, 1)
}

func TestServerErrorsDoNotReconnect(t *testing.T) {
	_, _, conn := startTestServer(t)
	before := conn.imapClient

	_, err := conn.Select("does not exist", true)
	assert.Error(t, err)
	assert.Same(t, before, conn.imapClient)
}

func TestIdleRecoversFromLostConnection(t *testing.T) {
	srv, be, conn := startTestServer(t)
	c := &Client{idleConnection: conn}

	wait := func() chan error {
		result := make(chan error, 1)
		go func() { result <- c.waitForMailboxUpdate("INBOX") }()
		time.Sleep(300 * time.Millisecond)
		return result
	}
	receive := func(result chan error) error {
		select {
		case err := <-result:
			return err
		case <-time.After(5 * time.Second):
			t.Fatal("waiting for mailbox update did not end")
			return nil
		}
	}

	result := wait()
	srv.ForEachConn(func(c server.Conn) { c.Close() })
	assert.Error(t, receive(result))

	result = wait()
	status := imap.NewMailboxStatus("INBOX", []imap.StatusItem{imap.StatusMessages})
	status.Messages = 2
	be.updates <- &backend.MailboxUpdate{Update: backend.NewUpdate("username", "INBOX"), MailboxStatus: status}
	assert.NoError(t, receive(result))
}
