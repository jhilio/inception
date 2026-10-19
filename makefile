.ONESHELL:






secrets:
	mkdir -p secrets
	echo "onesecrets" > secrets/the_secret.txt	

up: secrets
	cd srcs
	pwd
	docker compose up -d

down:
	cd srcs
	pwd
	docker compose down

