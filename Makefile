SHELL := /bin/bash

DB_NAME ?= library_system
DB_USER ?= library_app
DB_PASSWORD ?= LibraryApp_2026
APP_PORT ?= 8081
APP_HOST ?= 0.0.0.0
OG_SERVICE ?= opengauss
RUNTIME_DIR ?= .run
APP_PID_FILE := $(RUNTIME_DIR)/app.pid
APP_LOG_FILE := $(RUNTIME_DIR)/app.log

.PHONY: run clean status db-start db-stop db-init app-start app-stop prep

run: prep db-start db-init app-start status

prep:
	@mkdir -p "$(RUNTIME_DIR)"
	@command -v mvn >/dev/null || { echo "mvn not found, please install Maven first."; exit 1; }
	@command -v sudo >/dev/null || { echo "sudo not found, cannot manage openGauss service."; exit 1; }
	@command -v systemctl >/dev/null || { echo "systemctl not found, this Makefile targets systemd-based Linux hosts."; exit 1; }

db-start:
	@echo "==> Starting openGauss service: $(OG_SERVICE)"
	@sudo systemctl start "$(OG_SERVICE)"
	@sudo systemctl is-active --quiet "$(OG_SERVICE)" || { echo "Failed to start $(OG_SERVICE)."; exit 1; }

db-init:
	@echo "==> Initializing openGauss database: $(DB_NAME)"
	@sudo bash ./scripts/init_opengauss.sh "$(DB_NAME)" "$(DB_USER)" "$(DB_PASSWORD)"

app-start:
	@mkdir -p "$(RUNTIME_DIR)"
	@if [[ -f "$(APP_PID_FILE)" ]] && kill -0 "$$(cat "$(APP_PID_FILE)")" 2>/dev/null; then \
		echo "Application is already running with PID $$(cat "$(APP_PID_FILE)")"; \
		exit 0; \
	fi
	@echo "==> Starting web app on port $(APP_PORT)"
	@nohup mvn tomcat7:run -DskipTests -Dmaven.tomcat.port="$(APP_PORT)" -Dmaven.tomcat.host="$(APP_HOST)" >"$(APP_LOG_FILE)" 2>&1 & echo $$! >"$(APP_PID_FILE)"
	@for i in {1..60}; do \
		if ! kill -0 "$$(cat "$(APP_PID_FILE)")" 2>/dev/null; then \
			echo "Application exited unexpectedly. Check $(APP_LOG_FILE)"; \
			exit 1; \
		fi; \
		if ss -ltn 2>/dev/null | awk '{print $$4}' | grep -Eq "[:.]$(APP_PORT)$$"; then \
			echo "Application started successfully."; \
			exit 0; \
		fi; \
		sleep 2; \
	done; \
	echo "Timed out waiting for port $(APP_PORT). Check $(APP_LOG_FILE)"; \
	exit 1

app-stop:
	@if [[ -f "$(APP_PID_FILE)" ]]; then \
		PID="$$(cat "$(APP_PID_FILE)")"; \
		if kill -0 "$$PID" 2>/dev/null; then \
			echo "==> Stopping web app PID $$PID"; \
			pkill -TERM -P "$$PID" 2>/dev/null || true; \
			kill "$$PID" 2>/dev/null || true; \
			for i in {1..15}; do \
				if ! kill -0 "$$PID" 2>/dev/null; then \
					break; \
				fi; \
				sleep 1; \
			done; \
			if kill -0 "$$PID" 2>/dev/null; then \
				echo "==> Force killing PID $$PID"; \
				pkill -KILL -P "$$PID" 2>/dev/null || true; \
				kill -9 "$$PID" 2>/dev/null || true; \
			fi; \
		else \
			echo "Application PID file exists, but process is not running."; \
		fi; \
		rm -f "$(APP_PID_FILE)"; \
	else \
		echo "Application is not running."; \
	fi
	@fuser -k "$(APP_PORT)"/tcp 2>/dev/null || true

db-stop:
	@echo "==> Stopping openGauss service: $(OG_SERVICE)"
	@sudo systemctl stop "$(OG_SERVICE)"

status:
	@echo
	@echo "Application URL: http://127.0.0.1:$(APP_PORT)/login.html"
	@echo "Public URL:       http://188.166.186.248:$(APP_PORT)/login.html"
	@echo "App log:          $(APP_LOG_FILE)"
	@echo "openGauss:        sudo systemctl status $(OG_SERVICE)"

clean: app-stop db-stop
	@echo "==> Cleaning Maven build output"
	@mvn clean
	@rm -rf "$(RUNTIME_DIR)"
