# Этап сборки
FROM golang:1.22 AS builder

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY . .

# Сборка бинарника
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o main main.go parcel.go

# Финальный этап
FROM debian:bullseye-slim

# Устанавливаем SQLite
RUN apt-get update && apt-get install -y sqlite3 && rm -rf /var/lib/apt/lists/*

# Создаём директорию для БД
RUN mkdir -p /app && chmod 777 /app
WORKDIR /app

# Копируем бинарник
COPY --from=builder /app/main /app/main

# Команда запуска
CMD ["/app/main"]
