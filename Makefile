SECRETS := postgres_password
SECRETS_FILES := $(addprefix secrets/,$(SECRETS))

$(SECRETS_FILES):
	mkdir -p $(@D)
	openssl rand -hex 32 > $@

init: $(SECRETS_FILES)

up: init
	docker compose up
down:
	docker compose down

.PHONY: create_secrets
