SHELL := /usr/bin/bash

.DEFAULT_GOAL := help

# Optional variables
ID ?=
NUM ?=
TEST ?=
RUNTIME ?=

.PHONY: help login build build-push build-pull trace pack pack-push pack-pull \
        deploy deploy-status deploy-logs deploy-exec deploy-stop \
        test-build test-push test-pull test-run test-exec test-logs test-status test-stop \
        provision remove clean

help: ## Show this help
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9][a-zA-Z0-9_-]*:.*## / {printf "\033[36m%-18s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

login: ## Login to the container registry (ECR by default)
	./login.sh

build: ## Build the base image for the configured processor
	./build.sh

build-push: ## Push the base image to the configured registry
	./build.sh push

build-pull: ## Pull the base image from the configured registry
	./build.sh pull

trace: ## Trace/compile the configured model for the target processor
	./trace.sh

pack: ## Build the model server image (packs traced model + FastAPI)
	./pack.sh

pack-push: ## Push the model server image to the configured registry
	./pack.sh push

pack-pull: ## Pull the model server image from the configured registry
	./pack.sh pull

deploy: ## Deploy model servers to the configured runtime
	./deploy.sh run

deploy-status: ## Show model server status (NUM optional)
	./deploy.sh status $(NUM)

deploy-logs: ## Tail model server logs (NUM optional)
	./deploy.sh logs $(NUM)

deploy-exec: ## Exec into a model server container (ID=<number>)
	@if [ -z "$(ID)" ]; then echo "Usage: make deploy-exec ID=<number>"; exit 1; fi; \
	./deploy.sh exec $(ID)

deploy-stop: ## Stop and remove deployed model servers
	./deploy.sh stop

test-build: ## Build the test image
	./test.sh build

test-push: ## Push the test image
	./test.sh push

test-pull: ## Pull the test image
	./test.sh pull

test-run: ## Run tests (TEST=seq|rnd|bmk|bma). Empty TEST starts idle shell
	./test.sh run $(TEST)

test-exec: ## Exec into a test container (ID=<number>)
	@if [ -z "$(ID)" ]; then echo "Usage: make test-exec ID=<number>"; exit 1; fi; \
	./test.sh exec $(ID)

test-logs: ## Tail test container logs (NUM optional)
	./test.sh logs $(NUM)

test-status: ## Show test container status
	./test.sh status

test-stop: ## Stop test container(s)
	./test.sh stop

provision: ## Provision infra (if RUNTIME set, uses it; else reads config)
	./provision.sh $(RUNTIME)

remove: ## Remove infra (if RUNTIME set, uses it; else reads config)
	./remove.sh $(RUNTIME)

clean: ## Stop tests and model servers
	./test.sh stop || true
	./deploy.sh stop || true

