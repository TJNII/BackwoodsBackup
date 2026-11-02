.PHONY: *

SHELL=/bin/sh

# NOTE/TODO: Not bothering with git shas and whatnot today as this is not currently pushed to a registry.
IMAGE="tjnii/backwoods-backup"

all: test lint

container:
	DOCKER_BUILDKIT=0 docker build -t $(IMAGE) .

test: container
	@set -e; \
	redis_container_id=$$(docker run -d --name=backwoods_backup_test_redis valkey/valkey:latest); \
	trap 'docker rm -f "$$redis_container_id" >/dev/null 2>&1' EXIT; \
	docker run --rm \
		--tmpfs /ramdisk:size=1g \
		--link "$$redis_container_id:redis" \
		-e REDIS_URL=redis://redis \
		$(IMAGE) bundle exec rspec --fail-fast

lint: container
	docker run --rm $(IMAGE) bundle exec rubocop
