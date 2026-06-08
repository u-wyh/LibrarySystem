SHELL := /usr/bin/env bash

APP_NAME := library
WAR_FILE := target/library.war
TOMCAT_SERVICE := tomcat9
TOMCAT_PORT ?= 8081
TOMCAT_HOME ?= /var/lib/tomcat9
TOMCAT_WEBAPPS := $(TOMCAT_HOME)/webapps
TOMCAT_ROOT_WAR := $(TOMCAT_WEBAPPS)/ROOT.war
TOMCAT_SERVER_XML ?= /etc/tomcat9/server.xml
APP_BACKUP_DIR ?= $(TOMCAT_WEBAPPS)/backups

DB_SERVICE := opengauss
DB_HOST ?= 127.0.0.1
DB_PORT ?= 7654
DB_NAME ?= library_system
DB_USER ?= library_app
DB_PASSWORD ?= LibraryApp_2026

SUDO := $(shell [ "$$(id -u)" = "0" ] || printf sudo)
PUBLIC_IP := $(shell curl -4fsS --max-time 3 https://ifconfig.me 2>/dev/null || hostname -I 2>/dev/null | awk '{print $$1}')

.DEFAULT_GOAL := help
.PHONY: help run deps db db-start db-init build configure-tomcat free-port deploy restart stop status logs open-port clean

help:
	@echo "LibrarySystem Makefile"
	@echo
	@echo "常用命令:"
	@echo "  make run              一键启动: 依赖检查 + 数据库初始化/迁移 + 构建 + 部署 + 开端口"
	@echo "  make restart          重启 Tomcat"
	@echo "  make stop             停止 Tomcat"
	@echo "  make status           查看服务和端口状态"
	@echo "  make logs             查看 Tomcat 最新日志"
	@echo "  make clean            清理 Maven 构建产物"
	@echo
	@echo "可覆盖变量:"
	@echo "  TOMCAT_PORT=8081      Web 对外访问端口"
	@echo "  DB_NAME=library_system DB_USER=library_app DB_PASSWORD=LibraryApp_2026"
	@echo
	@echo "启动后访问:"
	@echo "  http://127.0.0.1:$(TOMCAT_PORT)/login.html"
	@if [[ -n "$(PUBLIC_IP)" ]]; then echo "  http://$(PUBLIC_IP):$(TOMCAT_PORT)/login.html"; fi

run: deps db build configure-tomcat deploy open-port status
	@echo
	@echo "启动完成。"
	@echo "本机访问: http://127.0.0.1:$(TOMCAT_PORT)/login.html"
	@if [[ -n "$(PUBLIC_IP)" ]]; then echo "公网访问: http://$(PUBLIC_IP):$(TOMCAT_PORT)/login.html"; fi
	@echo "如果云服务器仍无法访问，请确认云厂商安全组已放行 TCP $(TOMCAT_PORT)。"

deps:
	@echo "==> 检查并安装基础依赖"
	@if ! command -v mvn >/dev/null 2>&1 || ! systemctl list-unit-files | grep -q '^$(TOMCAT_SERVICE)\.service'; then \
		$(SUDO) apt-get update; \
		$(SUDO) apt-get install -y maven openjdk-17-jdk tomcat9 curl ufw; \
	fi
	@if ! systemctl list-unit-files | grep -q '^$(DB_SERVICE)\.service'; then \
		echo "==> 未发现 openGauss，尝试通过官方 PPA 安装"; \
		$(SUDO) apt-get update; \
		$(SUDO) apt-get install -y software-properties-common curl; \
		$(SUDO) add-apt-repository -y ppa:opengauss/opengauss; \
		$(SUDO) apt-get update; \
		$(SUDO) apt-get install -y opengauss; \
	fi

db: db-start db-init

db-start:
	@echo "==> 启动 openGauss"
	@if ! systemctl list-unit-files | grep -q '^$(DB_SERVICE)\.service'; then \
		echo "找不到 $(DB_SERVICE).service，请先安装 openGauss。"; \
		exit 1; \
	fi
	@$(SUDO) systemctl enable --now $(DB_SERVICE)
	@for i in {1..30}; do \
		if ss -ltn | grep -q ":$(DB_PORT) "; then exit 0; fi; \
		sleep 1; \
	done; \
	echo "openGauss 未在 $(DB_PORT) 端口就绪，请执行 make status 查看。"; \
	exit 1

db-init:
	@echo "==> 初始化数据库 $(DB_NAME) 并执行 v2 迁移"
	@bash scripts/init_opengauss.sh "$(DB_NAME)" "$(DB_USER)" "$(DB_PASSWORD)"

build:
	@echo "==> Maven 构建 WAR"
	@mvn clean package -DskipTests

configure-tomcat:
	@echo "==> 配置 Tomcat 对外端口 $(TOMCAT_PORT)"
	@if [[ ! -f "$(TOMCAT_SERVER_XML)" ]]; then \
		echo "找不到 $(TOMCAT_SERVER_XML)，请确认 Tomcat 9 已安装。"; \
		exit 1; \
	fi
	@$(SUDO) cp "$(TOMCAT_SERVER_XML)" "$(TOMCAT_SERVER_XML).bak.$$(date +%Y%m%d_%H%M%S)"
	@$(SUDO) perl -0pi -e 's/<Connector port="[0-9]+" protocol="HTTP\/1\.1"/<Connector port="$(TOMCAT_PORT)" protocol="HTTP\/1.1"/' "$(TOMCAT_SERVER_XML)"

deploy:
	@echo "==> 部署到 Tomcat ROOT"
	@if [[ ! -f "$(WAR_FILE)" ]]; then \
		echo "找不到 $(WAR_FILE)，请先执行 make build。"; \
		exit 1; \
	fi
	@$(SUDO) systemctl stop $(TOMCAT_SERVICE) || true
	@$(MAKE) --no-print-directory free-port
	@$(SUDO) rm -rf "$(TOMCAT_WEBAPPS)/ROOT"
	@if [[ -f "$(TOMCAT_ROOT_WAR)" ]]; then \
		$(SUDO) mkdir -p "$(TOMCAT_HOME)/deploy-backups"; \
		$(SUDO) cp "$(TOMCAT_ROOT_WAR)" "$(TOMCAT_HOME)/deploy-backups/ROOT_$$(date +%Y%m%d_%H%M%S).war"; \
	fi
	@$(SUDO) mkdir -p "$(APP_BACKUP_DIR)"
	@$(SUDO) chown tomcat:tomcat "$(APP_BACKUP_DIR)" || true
	@$(SUDO) cp "$(WAR_FILE)" "$(TOMCAT_ROOT_WAR)"
	@$(SUDO) chown tomcat:tomcat "$(TOMCAT_ROOT_WAR)" || true
	@$(SUDO) systemctl enable --now $(TOMCAT_SERVICE)
	@for i in {1..30}; do \
		if ss -ltn | grep -q ":$(TOMCAT_PORT) "; then exit 0; fi; \
		sleep 1; \
	done; \
	echo "Tomcat 未在 $(TOMCAT_PORT) 端口就绪，请执行 make logs 查看。"; \
	exit 1

free-port:
	@echo "==> 检查并释放 Web 端口 $(TOMCAT_PORT)"
	@pids="$$(ss -ltnp "sport = :$(TOMCAT_PORT)" 2>/dev/null | sed -n 's/.*pid=\([0-9]\+\).*/\1/p' | sort -u)"; \
	if [[ -n "$$pids" ]]; then \
		for pid in $$pids; do \
			echo "端口 $(TOMCAT_PORT) 被 PID $$pid 占用，停止该进程"; \
			$(SUDO) kill "$$pid" || true; \
		done; \
		for i in {1..10}; do \
			if ! ss -ltn "sport = :$(TOMCAT_PORT)" | grep -q ":$(TOMCAT_PORT) "; then exit 0; fi; \
			sleep 1; \
		done; \
		pids="$$(ss -ltnp "sport = :$(TOMCAT_PORT)" 2>/dev/null | sed -n 's/.*pid=\([0-9]\+\).*/\1/p' | sort -u)"; \
		for pid in $$pids; do \
			echo "PID $$pid 未退出，强制停止"; \
			$(SUDO) kill -9 "$$pid" || true; \
		done; \
	fi

open-port:
	@echo "==> 尝试放行防火墙端口 $(TOMCAT_PORT)/tcp"
	@if command -v ufw >/dev/null 2>&1; then \
		$(SUDO) ufw allow "$(TOMCAT_PORT)/tcp" || true; \
	fi
	@if command -v firewall-cmd >/dev/null 2>&1; then \
		$(SUDO) firewall-cmd --permanent --add-port="$(TOMCAT_PORT)/tcp" || true; \
		$(SUDO) firewall-cmd --reload || true; \
	fi

restart: db-start
	@$(SUDO) systemctl restart $(TOMCAT_SERVICE)
	@$(MAKE) --no-print-directory status

stop:
	@$(SUDO) systemctl stop $(TOMCAT_SERVICE)

status:
	@echo "==> systemd 服务状态"
	@systemctl is-active $(DB_SERVICE) 2>/dev/null | sed 's/^/openGauss: /' || true
	@systemctl is-active $(TOMCAT_SERVICE) 2>/dev/null | sed 's/^/Tomcat:    /' || true
	@echo
	@echo "==> 端口监听"
	@ss -ltnp | grep -E ":($(DB_PORT)|$(TOMCAT_PORT)) " || true
	@echo
	@echo "==> 访问地址"
	@echo "http://127.0.0.1:$(TOMCAT_PORT)/login.html"
	@if [[ -n "$(PUBLIC_IP)" ]]; then echo "http://$(PUBLIC_IP):$(TOMCAT_PORT)/login.html"; fi

logs:
	@$(SUDO) journalctl -u $(TOMCAT_SERVICE) -n 200 --no-pager

clean:
	@mvn clean
