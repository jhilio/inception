.ONESHELL:
.PHONY: secrets
.SILENT: 

secrets:
	mkdir -p secrets
	printf '%s' 'db_admin_password' > secrets/db_admin_password.txt
	printf '%s' 'db_user_password' > secrets/db_user_password.txt
	printf '%s' 'db_wp_password' > secrets/db_wp_password.txt
#
	printf '%s' 'wp_admin_password' > secrets/wp_admin_password.txt
	printf '%s' 'wp_user_password' > secrets/wp_user_password.txt
	printf '%s' 'ftp_password' > secrets/ftp_password.txt
	chmod 600 secrets/*.txt
	echo """THIS IS ONLY A TEMPLATE
	PLEASE FILL IN REAL SECRETS"""


create_databases:
	mkdir -p ~/data/wordpressdatabase/
	mkdir -p ~/data/mariadatabase/
	mkdir -p ~/data/redisdatabase/

up: create_databases
	cd srcs
	docker compose up -d 

down: create_databases
	cd srcs
	docker compose down

re: down up

status: 
	cd srcs
	docker compose ps

test: create_databases
	cd srcs
	docker compose down
	docker compose up -d --build 
	docker compose logs -f

log:
	cd srcs
	docker compose logs -f

start: up
stop: down
