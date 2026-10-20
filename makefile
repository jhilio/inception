.ONESHELL:






secrets:
	mkdir -p secrets
	echo "onesecrets" > secrets/the_secret.txt	

up: secrets
	cd srcs
	docker compose up -d --build

down:
	cd srcs
	docker compose down


re: down up

log:
	cd srcs
	docker compose logs -f
