.PHONY: proto build test test-race up down migrate lint clean

PROTO_DIR := proto
GEN_DIR := gen

proto:
	mkdir -p $(GEN_DIR)
	protoc --proto_path=$(PROTO_DIR) \
		--go_out=$(GEN_DIR) --go_opt=paths=source_relative \
		--go-grpc_out=$(GEN_DIR) --go-grpc_opt=paths=source_relative \
		$(PROTO_DIR)/goqueue/v1/goqueue.proto

build:
	go build -o bin/coordinator ./cmd/coordinator
	go build -o bin/worker ./cmd/worker

test:
	go test -v ./...

test-race:
	go test -race -count=3 ./...

up:
	docker compose up -d postgres prometheus

down:
	docker compose down -v

migrate:
	docker compose exec -T postgres psql -U goqueue -d goqueue < migrations/001_init.sql

lint:
	go vet ./...

clean:
	rm -rf bin/ $(GEN_DIR)/
