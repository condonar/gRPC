include .env
export

db-up:
	@docker compose up -d db

db-down:
	@docker compose down db

db-cleanup:
	@read -p "Очистить все volume файлы окружения? Опасность потери данных. [y/N]: " ans; \
	if [ "$$ans" = "y" ]; then \
		docker compose down db && \
		rm -rf ./out/pgdata && \
		echo "Файлы окружения очищены"; \
	else \
		echo "Очистка окружения отменена"; \
	fi

migrate-up:
	@make migrate-action action=up

migrate-down:
	@make migrate-action action=down

migrate-action:
	@if [ -z "$(action)" ]; then \
		echo "Отсутствует необходимый параметр action. Пример make migrate-action seq=init"; \
		exit 1; \
	fi; \
	docker compose run --rm db-migrate \
		-path /migrations \
		-database postgres://${DATABASE_USER}:${DATABASE_PASSWORD}@db:5432/${DATABASE_NAME}?sslmode=disable \
		$(action)

build:
	@mkdir -p ./bin
	@go build -o ./bin/sso ./cmd/sso
run: build
	@./bin/sso --config=./config/local.yaml

test:
	@go test ./tests -v -count=1