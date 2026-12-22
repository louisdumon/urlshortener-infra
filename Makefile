SECRETS := postgres_password

create_secrets:
	mkdir -p secrets
	touch $(addprefix secrets/,$(SECRETS))

init: create_secrets

.PHONY: create_secrets
