// Command share-server serves BladeWatch's live trip location sharing: the car uploads positions
// while the owner shares a manual trip, and anyone with the link watches the car on a map. See
// share/README.md and share/API.md.
package main

import (
	"context"
	"errors"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"bladewatch/share/internal/config"
	"bladewatch/share/internal/server"
	"bladewatch/share/internal/share"
	"bladewatch/share/internal/store"
)

func main() {
	cfg, err := config.Load(os.Getenv)
	if err != nil {
		log.Fatalf("config: %v", err)
	}
	st, err := store.Open(cfg.DBPath)
	if err != nil {
		log.Fatalf("database: %v", err)
	}
	defer st.Close()

	srv := server.Build(server.Options{Store: st, AdminPassword: cfg.AdminPassword, PublicBaseURL: cfg.PublicBaseURL})
	public := &http.Server{Addr: cfg.PublicAddr, Handler: srv.Public, ReadHeaderTimeout: 10 * time.Second}
	admin := &http.Server{Addr: cfg.AdminAddr, Handler: srv.Admin, ReadHeaderTimeout: 10 * time.Second}

	janitorCtx, stopJanitor := context.WithCancel(context.Background())
	defer stopJanitor()
	go share.RunJanitor(janitorCtx, st, time.Now)

	errs := make(chan error, 2)
	for _, s := range []*http.Server{public, admin} {
		go func(s *http.Server) {
			if err := s.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
				errs <- err
			}
		}(s)
	}
	log.Printf("share-server: public %s, admin %s, viewer links on %s", cfg.PublicAddr, cfg.AdminAddr, cfg.PublicBaseURL)

	stop := make(chan os.Signal, 1)
	signal.Notify(stop, syscall.SIGINT, syscall.SIGTERM)
	select {
	case err := <-errs:
		log.Printf("listener failed: %v", err)
	case <-stop:
	}
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	public.Shutdown(ctx)
	admin.Shutdown(ctx)
}
