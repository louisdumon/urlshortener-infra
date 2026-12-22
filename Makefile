SECRETS := postgres_password

create_secrets:
	mkdir -p secrets
	touch $(addprefix secrets/,$(SECRETS))

init: create_secrets

run: init
	docker compose up

.PHONY: create_secrets
