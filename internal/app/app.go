package app

import (
	"context"
	"fmt"
	grpcapp "grpc-service/internal/app/grpc"
	"grpc-service/internal/services/auth"
	"grpc-service/internal/storage/postgres"
	"log/slog"
	"time"
)

type App struct {
	GRPCSrv *grpcapp.App
	Storage *postgres.Storage
}

func New(
	log *slog.Logger,
	grpcPort int,
	tokenTTL time.Duration,
	dsn string,
	connectTimeout time.Duration,
) *App {
	ctx, cancel := context.WithTimeout(context.Background(), connectTimeout)
	defer cancel()

	storage, err := postgres.New(ctx, dsn)
	if err != nil {
		panic(fmt.Errorf("failed to init storage: %w", err))
	}

	authService := auth.New(log, storage, storage, storage, tokenTTL)
	grpcApp := grpcapp.New(log, authService, grpcPort)

	return &App{
		GRPCSrv: grpcApp,
		Storage: storage,
	}
}
